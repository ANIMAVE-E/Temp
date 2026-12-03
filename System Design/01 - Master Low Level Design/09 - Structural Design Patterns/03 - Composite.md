# Composite

*Master Low Level Design › Structural Design Patterns*

Source: https://algorithmxlr8.io/lld/composite

> The Composite Design Pattern is a structural pattern that lets you treat individual objects and groups of objects in exactly the same way.

It gives you the ability to build tree-shaped structures such as file systems, UI layouts, or org charts where a single element and a container full of elements both respond to the same operations.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245785531-c2642dc9.png

It becomes the right tool when:

- You are modeling structures where something can be either a single item or a collection of items.
- You want to run the same operation across an entire hierarchy without caring whether a node is a leaf or a branch.
- You want to get rid of messy conditional logic that checks "is this a single object or a group" before doing anything.

Let's walk through a hands-on example and see how the Composite Pattern helps you build hierarchical systems that are clean, consistent, and easy to extend.

---

## 1. The Problem: Modeling an Organization Chart

Imagine you are building a company hierarchy system. The structure needs to handle:

- Employees who have a name and a salary.
- Managers who can oversee employees and other managers, nested as deep as needed.

Every person in the org should support:

- `getSalary()` individual salary, or the total salary bill of everyone under a manager.
- `printStructure()` print the person with indentation to show their level in the hierarchy.
- `remove()` remove an employee, or a manager along with their entire team.

---

#### The Naive Approach

The first instinct is to create two completely separate classes with no shared interface, and just type-check every item before operating on it:

**Employee class**

**javascript**

```javascript
class Employee {
    private String name;
    private int salary;

    public Employee(String name, int salary) {
        this.name = name;
        this.salary = salary;
    }

    public int getSalary() { return salary; }

    public void printStructure(String indent) {
        System.out.println(indent + name);
    }

    public void remove() {
        System.out.println("Removing employee: " + name);
    }
}
```

**python**

```python
class Employee:
    def __init__(self, name, salary):
        self.name = name
        self.salary = salary

    def get_salary(self):
        return self.salary

    def print_structure(self, indent):
        print(f"{indent}{self.name}")

    def remove(self):
        print(f"Removing employee: {self.name}")


if __name__ == "__main__":
    emp = Employee("Developer 1", 80000)
    emp.print_structure("")
    print(f"Salary: {emp.get_salary()}")
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Employee emp = new Employee("Developer 1", 80000);
        emp.printStructure("");
        System.out.println("Salary: " + emp.getSalary());
    }
}

class Employee {
    private String name;
    private int salary;

    public Employee(String name, int salary) {
        this.name = name;
        this.salary = salary;
    }

    public int getSalary() { return salary; }

    public void printStructure(String indent) {
        System.out.println(indent + name);
    }

    public void remove() {
        System.out.println("Removing employee: " + name);
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Employee {
    string name;
    int salary;
public:
    Employee(string name, int salary) : name(name), salary(salary) {}

    int getSalary() { return salary; }

    void printStructure(string indent) {
        cout << indent << name << endl;
    }

    void remove() {
        cout << "Removing employee: " << name << endl;
    }
};

int main() {
    Employee emp("Developer 1", 80000);
    emp.printStructure("");
    cout << "Salary: " << emp.getSalary() << endl;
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
        Employee emp = new Employee("Developer 1", 80000);
        emp.PrintStructure("");
        Console.WriteLine("Salary: " + emp.GetSalary());
    }
}

class Employee
{
    private string name;
    private int salary;

    public Employee(string name, int salary)
    {
        this.name = name;
        this.salary = salary;
    }

    public int GetSalary() { return salary; }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + name);
    }

    public void Remove()
    {
        Console.WriteLine("Removing employee: " + name);
    }
}

```

**go**

```go
package main

import "fmt"

type Employee struct {
	name   string
	salary int
}

func NewEmployee(name string, salary int) *Employee {
	return &Employee{name: name, salary: salary}
}

func (e *Employee) GetSalary() int { return e.salary }

func (e *Employee) PrintStructure(indent string) {
	fmt.Println(indent + e.name)
}

func (e *Employee) Remove() {
	fmt.Println("Removing employee: " + e.name)
}

func main() {
	emp := NewEmployee("Developer 1", 80000)
	emp.PrintStructure("")
	fmt.Println("Salary:", emp.GetSalary())
}

```

**Manager class (with type checks)**

**javascript**

```javascript
class Manager {
    private String name;
    private List<Object> reports = new ArrayList<>();

    public Manager(String name) { this.name = name; }

    public void add(Object item) { reports.add(item); }

    public int getSalary() {
        int total = 0;
        for (Object item : reports) {
            if (item instanceof Employee) {
                total += ((Employee) item).getSalary();
            } else if (item instanceof Manager) {
                total += ((Manager) item).getSalary();
            }
        }
        return total;
    }

    public void printStructure(String indent) {
        System.out.println(indent + name + " [Manager]");
        for (Object item : reports) {
            if (item instanceof Employee) {
                ((Employee) item).printStructure(indent + "  ");
            } else if (item instanceof Manager) {
                ((Manager) item).printStructure(indent + "  ");
            }
        }
    }

    public void remove() {
        for (Object item : reports) {
            if (item instanceof Employee) {
                ((Employee) item).remove();
            } else if (item instanceof Manager) {
                ((Manager) item).remove();
            }
        }
        System.out.println("Removing manager: " + name);
    }
}
```

**python**

```python
class Employee:
    def __init__(self, name, salary):
        self.name = name
        self.salary = salary

    def get_salary(self):
        return self.salary

    def print_structure(self, indent):
        print(f"{indent}{self.name}")

    def remove(self):
        print(f"Removing employee: {self.name}")


class Manager:
    def __init__(self, name):
        self.name = name
        self.reports = []

    def add(self, item):
        self.reports.append(item)

    def get_salary(self):
        total = 0
        for item in self.reports:
            if isinstance(item, Employee):
                total += item.get_salary()
            elif isinstance(item, Manager):
                total += item.get_salary()
        return total

    def print_structure(self, indent):
        print(f"{indent}{self.name} [Manager]")
        for item in self.reports:
            if isinstance(item, Employee):
                item.print_structure(indent + "  ")
            elif isinstance(item, Manager):
                item.print_structure(indent + "  ")

    def remove(self):
        for item in self.reports:
            if isinstance(item, Employee):
                item.remove()
            elif isinstance(item, Manager):
                item.remove()
        print(f"Removing manager: {self.name}")


if __name__ == "__main__":
    dev1 = Employee("Developer 1", 80000)
    dev2 = Employee("Developer 2", 75000)

    eng_manager = Manager("Engineering Manager")
    eng_manager.add(dev1)
    eng_manager.add(dev2)

    print(f"Total salary: {eng_manager.get_salary()}")
    eng_manager.print_structure("")
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Employee dev1 = new Employee("Developer 1", 80000);
        Employee dev2 = new Employee("Developer 2", 75000);

        Manager engManager = new Manager("Engineering Manager");
        engManager.add(dev1);
        engManager.add(dev2);

        System.out.println("Total salary: " + engManager.getSalary());
        engManager.printStructure("");
    }
}

class Employee {
    private String name;
    private int salary;

    public Employee(String name, int salary) {
        this.name = name;
        this.salary = salary;
    }

    public int getSalary() { return salary; }

    public void printStructure(String indent) {
        System.out.println(indent + name);
    }

    public void remove() {
        System.out.println("Removing employee: " + name);
    }
}

class Manager {
    private String name;
    private List<Object> reports = new ArrayList<>();

    public Manager(String name) { this.name = name; }

    public void add(Object item) { reports.add(item); }

    public int getSalary() {
        int total = 0;
        for (Object item : reports) {
            if (item instanceof Employee) {
                total += ((Employee) item).getSalary();
            } else if (item instanceof Manager) {
                total += ((Manager) item).getSalary();
            }
        }
        return total;
    }

    public void printStructure(String indent) {
        System.out.println(indent + name + " [Manager]");
        for (Object item : reports) {
            if (item instanceof Employee) {
                ((Employee) item).printStructure(indent + "  ");
            } else if (item instanceof Manager) {
                ((Manager) item).printStructure(indent + "  ");
            }
        }
    }

    public void remove() {
        for (Object item : reports) {
            if (item instanceof Employee) {
                ((Employee) item).remove();
            } else if (item instanceof Manager) {
                ((Manager) item).remove();
            }
        }
        System.out.println("Removing manager: " + name);
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Base {
public:
    virtual ~Base() = default;
};

class Employee : public Base {
    string name;
    int salary;
public:
    Employee(string name, int salary) : name(name), salary(salary) {}
    int getSalary() { return salary; }
    void printStructure(string indent) { cout << indent << name << endl; }
    void remove() { cout << "Removing employee: " << name << endl; }
};

class Manager : public Base {
    string name;
    vector<Base*> reports;
public:
    Manager(string name) : name(name) {}
    void add(Base* item) { reports.push_back(item); }

    int getSalary() {
        int total = 0;
        for (auto item : reports) {
            if (auto e = dynamic_cast<Employee*>(item)) total += e->getSalary();
            else if (auto m = dynamic_cast<Manager*>(item)) total += m->getSalary();
        }
        return total;
    }

    void printStructure(string indent) {
        cout << indent << name << " [Manager]" << endl;
        for (auto item : reports) {
            if (auto e = dynamic_cast<Employee*>(item)) e->printStructure(indent + "  ");
            else if (auto m = dynamic_cast<Manager*>(item)) m->printStructure(indent + "  ");
        }
    }

    void remove() {
        for (auto item : reports) {
            if (auto e = dynamic_cast<Employee*>(item)) e->remove();
            else if (auto m = dynamic_cast<Manager*>(item)) m->remove();
        }
        cout << "Removing manager: " << name << endl;
    }
};

int main() {
    Employee dev1("Developer 1", 80000);
    Employee dev2("Developer 2", 75000);

    Manager engManager("Engineering Manager");
    engManager.add(&dev1);
    engManager.add(&dev2);

    cout << "Total salary: " << engManager.getSalary() << endl;
    engManager.printStructure("");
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
        Employee dev1 = new Employee("Developer 1", 80000);
        Employee dev2 = new Employee("Developer 2", 75000);

        Manager engManager = new Manager("Engineering Manager");
        engManager.Add(dev1);
        engManager.Add(dev2);

        Console.WriteLine("Total salary: " + engManager.GetSalary());
        engManager.PrintStructure("");
    }
}

class Employee
{
    private string name;
    private int salary;

    public Employee(string name, int salary)
    {
        this.name = name;
        this.salary = salary;
    }

    public int GetSalary() { return salary; }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + name);
    }

    public void Remove()
    {
        Console.WriteLine("Removing employee: " + name);
    }
}

class Manager
{
    private string name;
    private List<object> reports = new List<object>();

    public Manager(string name) { this.name = name; }

    public void Add(object item) { reports.Add(item); }

    public int GetSalary()
    {
        int total = 0;
        foreach (object item in reports)
        {
            if (item is Employee)
            {
                total += ((Employee)item).GetSalary();
            }
            else if (item is Manager)
            {
                total += ((Manager)item).GetSalary();
            }
        }
        return total;
    }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + name + " [Manager]");
        foreach (object item in reports)
        {
            if (item is Employee)
            {
                ((Employee)item).PrintStructure(indent + "  ");
            }
            else if (item is Manager)
            {
                ((Manager)item).PrintStructure(indent + "  ");
            }
        }
    }

    public void Remove()
    {
        foreach (object item in reports)
        {
            if (item is Employee)
            {
                ((Employee)item).Remove();
            }
            else if (item is Manager)
            {
                ((Manager)item).Remove();
            }
        }
        Console.WriteLine("Removing manager: " + name);
    }
}

```

**go**

```go
package main

import "fmt"

type Employee struct {
	name   string
	salary int
}

func NewEmployee(name string, salary int) *Employee {
	return &Employee{name: name, salary: salary}
}

func (e *Employee) GetSalary() int { return e.salary }

func (e *Employee) PrintStructure(indent string) {
	fmt.Println(indent + e.name)
}

func (e *Employee) Remove() {
	fmt.Println("Removing employee: " + e.name)
}

type Manager struct {
	name    string
	reports []interface{}
}

func NewManager(name string) *Manager {
	return &Manager{name: name}
}

func (m *Manager) Add(item interface{}) { m.reports = append(m.reports, item) }

func (m *Manager) GetSalary() int {
	total := 0
	for _, item := range m.reports {
		if e, ok := item.(*Employee); ok {
			total += e.GetSalary()
		} else if mg, ok := item.(*Manager); ok {
			total += mg.GetSalary()
		}
	}
	return total
}

func (m *Manager) PrintStructure(indent string) {
	fmt.Println(indent + m.name + " [Manager]")
	for _, item := range m.reports {
		if e, ok := item.(*Employee); ok {
			e.PrintStructure(indent + "  ")
		} else if mg, ok := item.(*Manager); ok {
			mg.PrintStructure(indent + "  ")
		}
	}
}

func (m *Manager) Remove() {
	for _, item := range m.reports {
		if e, ok := item.(*Employee); ok {
			e.Remove()
		} else if mg, ok := item.(*Manager); ok {
			mg.Remove()
		}
	}
	fmt.Println("Removing manager: " + m.name)
}

func main() {
	dev1 := NewEmployee("Developer 1", 80000)
	dev2 := NewEmployee("Developer 2", 75000)

	engManager := NewManager("Engineering Manager")
	engManager.Add(dev1)
	engManager.Add(dev2)

	fmt.Println("Total salary:", engManager.GetSalary())
	engManager.PrintStructure("")
}

```

And here is what the structure looks like:

![image.png](../images/composite/1778245785620-ed866532.png)

#### 

#### Where This Design Falls Apart

**1. Repetitive Type Checks** Every single operation `getSalary()`, `printStructure()`, `remove()` is full of `instanceof` checks and casting. The same ugly pattern is copied across every method that walks the tree.

**2. No Shared Abstraction** `Employee` and `Manager` share no common interface. You cannot write clean generic code like:

**javascript**

```javascript
List<OrgMember> team = List.of(employee, manager);
for (OrgMember member : team) {
    member.remove();
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrgMember(ABC):
    @abstractmethod
    def get_salary(self):
        pass

    @abstractmethod
    def print_structure(self, indent):
        pass

    @abstractmethod
    def remove(self):
        pass


class Employee(OrgMember):
    def __init__(self, name, salary):
        self.name = name
        self.salary = salary

    def get_salary(self):
        return self.salary

    def print_structure(self, indent):
        print(f"{indent}- {self.name} (${self.salary})")

    def remove(self):
        print(f"Removing employee: {self.name}")


class Manager(OrgMember):
    def __init__(self, name):
        self.name = name
        self.reports = []

    def add_member(self, member):
        self.reports.append(member)

    def remove_member(self, member):
        self.reports.remove(member)

    def get_salary(self):
        total = 0
        for member in self.reports:
            total += member.get_salary()
        return total

    def print_structure(self, indent):
        print(f"{indent}+ {self.name} [Manager]")
        for member in self.reports:
            member.print_structure(indent + "  ")

    def remove(self):
        for member in self.reports:
            member.remove()
        print(f"Removing manager: {self.name}")


if __name__ == "__main__":
    employee = Employee("Developer 1", 80000)
    manager = Manager("Engineering Manager")
    manager.add_member(employee)

    team = [employee, manager]
    for member in team:
        member.remove()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        OrgMember employee = new Employee("Developer 1", 80000);
        Manager managerObj = new Manager("Engineering Manager");
        managerObj.addMember(employee);
        OrgMember manager = managerObj;

        List<OrgMember> team = List.of(employee, manager);
        for (OrgMember member : team) {
            member.remove();
        }
    }
}

interface OrgMember {
    int getSalary();
    void printStructure(String indent);
    void remove();
}

class Employee implements OrgMember {
    private final String name;
    private final int salary;

    public Employee(String name, int salary) {
        this.name = name;
        this.salary = salary;
    }

    @Override
    public int getSalary() {
        return salary;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "- " + name + " ($" + salary + ")");
    }

    @Override
    public void remove() {
        System.out.println("Removing employee: " + name);
    }
}

class Manager implements OrgMember {
    private final String name;
    private final List<OrgMember> reports = new ArrayList<>();

    public Manager(String name) {
        this.name = name;
    }

    public void addMember(OrgMember member) {
        reports.add(member);
    }

    public void removeMember(OrgMember member) {
        reports.remove(member);
    }

    @Override
    public int getSalary() {
        int total = 0;
        for (OrgMember member : reports) {
            total += member.getSalary();
        }
        return total;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "+ " + name + " [Manager]");
        for (OrgMember member : reports) {
            member.printStructure(indent + "  ");
        }
    }

    @Override
    public void remove() {
        for (OrgMember member : reports) {
            member.remove();
        }
        System.out.println("Removing manager: " + name);
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class OrgMember {
public:
    virtual int getSalary() = 0;
    virtual void printStructure(const string& indent) = 0;
    virtual void remove() = 0;
    virtual ~OrgMember() = default;
};

class Employee : public OrgMember {
    string name;
    int salary;
public:
    Employee(string name, int salary) : name(name), salary(salary) {}

    int getSalary() override { return salary; }

    void printStructure(const string& indent) override {
        cout << indent << "- " << name << " ($" << salary << ")" << endl;
    }

    void remove() override {
        cout << "Removing employee: " << name << endl;
    }
};

class Manager : public OrgMember {
    string name;
    vector<OrgMember*> reports;
public:
    Manager(string name) : name(name) {}

    void addMember(OrgMember* member) { reports.push_back(member); }
    void removeMember(OrgMember* member) {
        reports.erase(std::remove(reports.begin(), reports.end(), member), reports.end());
    }

    int getSalary() override {
        int total = 0;
        for (auto member : reports) total += member->getSalary();
        return total;
    }

    void printStructure(const string& indent) override {
        cout << indent << "+ " << name << " [Manager]" << endl;
        for (auto member : reports) member->printStructure(indent + "  ");
    }

    void remove() override {
        for (auto member : reports) member->remove();
        cout << "Removing manager: " << name << endl;
    }
};

int main() {
    Employee employee("Developer 1", 80000);
    Manager manager("Engineering Manager");
    manager.addMember(&employee);

    vector<OrgMember*> team = { &employee, &manager };
    for (auto member : team) {
        member->remove();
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
        OrgMember employee = new Employee("Developer 1", 80000);
        Manager managerObj = new Manager("Engineering Manager");
        managerObj.AddMember(employee);
        OrgMember manager = managerObj;

        List<OrgMember> team = new List<OrgMember> { employee, manager };
        foreach (OrgMember member in team)
        {
            member.Remove();
        }
    }
}

interface OrgMember
{
    int GetSalary();
    void PrintStructure(string indent);
    void Remove();
}

class Employee : OrgMember
{
    private readonly string name;
    private readonly int salary;

    public Employee(string name, int salary)
    {
        this.name = name;
        this.salary = salary;
    }

    public int GetSalary()
    {
        return salary;
    }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + "- " + name + " ($" + salary + ")");
    }

    public void Remove()
    {
        Console.WriteLine("Removing employee: " + name);
    }
}

class Manager : OrgMember
{
    private readonly string name;
    private readonly List<OrgMember> reports = new List<OrgMember>();

    public Manager(string name)
    {
        this.name = name;
    }

    public void AddMember(OrgMember member)
    {
        reports.Add(member);
    }

    public void RemoveMember(OrgMember member)
    {
        reports.Remove(member);
    }

    public int GetSalary()
    {
        int total = 0;
        foreach (OrgMember member in reports)
        {
            total += member.GetSalary();
        }
        return total;
    }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + "+ " + name + " [Manager]");
        foreach (OrgMember member in reports)
        {
            member.PrintStructure(indent + "  ");
        }
    }

    public void Remove()
    {
        foreach (OrgMember member in reports)
        {
            member.Remove();
        }
        Console.WriteLine("Removing manager: " + name);
    }
}

```

**go**

```go
package main

import "fmt"

type OrgMember interface {
	GetSalary() int
	PrintStructure(indent string)
	Remove()
}

type Employee struct {
	name   string
	salary int
}

func NewEmployee(name string, salary int) *Employee {
	return &Employee{name: name, salary: salary}
}

func (e *Employee) GetSalary() int {
	return e.salary
}

func (e *Employee) PrintStructure(indent string) {
	fmt.Printf("%s- %s ($%d)\n", indent, e.name, e.salary)
}

func (e *Employee) Remove() {
	fmt.Println("Removing employee: " + e.name)
}

type Manager struct {
	name    string
	reports []OrgMember
}

func NewManager(name string) *Manager {
	return &Manager{name: name}
}

func (m *Manager) AddMember(member OrgMember) {
	m.reports = append(m.reports, member)
}

func (m *Manager) RemoveMember(member OrgMember) {
	for i, r := range m.reports {
		if r == member {
			m.reports = append(m.reports[:i], m.reports[i+1:]...)
			return
		}
	}
}

func (m *Manager) GetSalary() int {
	total := 0
	for _, member := range m.reports {
		total += member.GetSalary()
	}
	return total
}

func (m *Manager) PrintStructure(indent string) {
	fmt.Println(indent + "+ " + m.name + " [Manager]")
	for _, member := range m.reports {
		member.PrintStructure(indent + "  ")
	}
}

func (m *Manager) Remove() {
	for _, member := range m.reports {
		member.Remove()
	}
	fmt.Println("Removing manager: " + m.name)
}

func main() {
	var employee OrgMember = NewEmployee("Developer 1", 80000)
	managerObj := NewManager("Engineering Manager")
	managerObj.AddMember(employee)
	var manager OrgMember = managerObj

	team := []OrgMember{employee, manager}
	for _, member := range team {
		member.Remove()
	}
}

```

**3. Violates Open/Closed Principle** Want to add a `Contractor` or `Intern` type? You must crack open the `Manager` class and add a new `instanceof` branch to every single method.

**4. Fragile Recursive Logic** Calculating total salary or removing a deeply nested team becomes a tangled web of nested conditionals. One missed type check and someone silently disappears from the payroll.

---

#### What We Actually Need

A cleaner design should:

- Introduce a shared interface like `OrgMember` that both `Employee` and `Manager` implement.
- Let managers hold a list of `OrgMember` instead of raw `Object` references.
- Support recursive operations with zero type checking.
- Make adding new member types painless without touching any existing class.

This is exactly the problem the Composite Design Pattern was built to solve.

---

## 2. What is the Composite Pattern?

The Composite Pattern is a structural pattern that arranges objects into tree structures and lets clients interact with both individual items and entire groups through exactly the same interface.

Two core ideas define it:

**1. Uniform Interface** Both leaf nodes (no children) and composite nodes (contain children) implement the same interface. The client calls the same methods on a single employee or an entire department no special casing, no type checking.

**2. Recursive Composition** A composite holds a list of components, and each of those components can itself be a composite. This lets you build hierarchies of any depth without any extra handling at any level.

![image.png](../images/composite/1778245785708-670484c8.png)

#### 

#### The Four Participants

**1. Component Interface `OrgMember`** The shared contract that every node in the hierarchy must fulfill. It declares `getSalary()`, `printStructure()`, and `remove()`. The client only ever talks to this interface and never needs to know what sits behind it.

**2. Leaf `Employee`** The end node in the tree. It has no one reporting to it. It implements `OrgMember` directly returns its own salary, prints its own name, and removes itself. No delegation, no children, no complexity.

**3. Composite `Manager`** A node that holds a list of `OrgMember` objects and implements the same interface by passing work down to them. `getSalary()` adds up every report's salary. `printStructure()` prints the manager then asks each report to do the same. `remove()` clears the entire team then removes itself.

**4. Client `OrgChartApp`** Navigates and operates on the entire hierarchy through the `OrgMember` interface alone. It calls `getSalary()` on the CEO and gets the total company payroll. It has no idea whether it is dealing with a single employee or a department of fifty people.

---

## 3. How It Works

Here is the Composite workflow step by step, using our org chart example. The client calls one operation on the CEO and it ripples down through every manager and employee automatically.

**

Step 1: Build the tree** The client creates leaf objects (`Employee`) and composite objects (`Manager`), then adds employees under their respective managers and managers under the CEO.  
**

**Step 2: Call an operation on the root** The client calls `getSalary()` on the CEO. It does not need to know anything about the structure beneath.

**Step 3: The composite delegates downward** The CEO iterates over its direct reports Engineering Manager and Sales Manager and calls `getSalary()` on each one.

**Step 4: Leaves return their values directly** When `getSalary()` reaches Developer 1 or Sales Rep 2, the employee simply returns their own salary. No delegation, no further recursion.

**Step 5: Nested composites keep recursing** When `getSalary()` reaches a Manager, that manager calls `getSalary()` on each of their own reports and waits for every result to come back.

**Step 6: Results bubble back up** Each manager sums the salaries of their team and returns the total upward. Engineering Manager returns 155k, Sales Manager returns 115k, and the CEO gets the full company payroll of 270k from a single method call.

---

## 4. Implementing the Composite Pattern

Let's build the org chart system step by step, starting with a shared interface so every member of the hierarchy can be treated the same way.

---

##### Step 1: Define the Component Interface

Every node in the tree whether a single employee or an entire department implements this contract. No type checks, no special cases.

**javascript**

```javascript
interface OrgMember {
    int getSalary();
    void printStructure(String indent);
    void remove();
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrgMember(ABC):
    @abstractmethod
    def get_salary(self):
        pass

    @abstractmethod
    def print_structure(self, indent):
        pass

    @abstractmethod
    def remove(self):
        pass


if __name__ == "__main__":
    print("OrgMember interface defined.")
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        System.out.println("OrgMember interface defined.");
    }
}

interface OrgMember {
    int getSalary();
    void printStructure(String indent);
    void remove();
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class OrgMember {
public:
    virtual int getSalary() = 0;
    virtual void printStructure(const string& indent) = 0;
    virtual void remove() = 0;
    virtual ~OrgMember() = default;
};

int main() {
    cout << "OrgMember interface defined." << endl;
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
        Console.WriteLine("OrgMember interface defined.");
    }
}

interface OrgMember
{
    int GetSalary();
    void PrintStructure(string indent);
    void Remove();
}

```

**go**

```go
package main

import "fmt"

type OrgMember interface {
	GetSalary() int
	PrintStructure(indent string)
	Remove()
}

func main() {
	fmt.Println("OrgMember interface defined.")
}

```

##### Step 2: Create the Leaf Class `Employee`

An employee is a leaf node. They have no reports, no delegation. They simply return their own data.

**javascript**

```javascript
class Employee implements OrgMember {
    private final String name;
    private final int salary;

    public Employee(String name, int salary) {
        this.name = name;
        this.salary = salary;
    }

    @Override
    public int getSalary() {
        return salary;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "- " + name + " ($" + salary + ")");
    }

    @Override
    public void remove() {
        System.out.println("Removing employee: " + name);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrgMember(ABC):
    @abstractmethod
    def get_salary(self):
        pass

    @abstractmethod
    def print_structure(self, indent):
        pass

    @abstractmethod
    def remove(self):
        pass


class Employee(OrgMember):
    def __init__(self, name, salary):
        self.name = name
        self.salary = salary

    def get_salary(self):
        return self.salary

    def print_structure(self, indent):
        print(f"{indent}- {self.name} (${self.salary})")

    def remove(self):
        print(f"Removing employee: {self.name}")


if __name__ == "__main__":
    emp = Employee("Developer 1", 80000)
    emp.print_structure("")
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        OrgMember emp = new Employee("Developer 1", 80000);
        emp.printStructure("");
    }
}

interface OrgMember {
    int getSalary();
    void printStructure(String indent);
    void remove();
}

class Employee implements OrgMember {
    private final String name;
    private final int salary;

    public Employee(String name, int salary) {
        this.name = name;
        this.salary = salary;
    }

    @Override
    public int getSalary() {
        return salary;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "- " + name + " ($" + salary + ")");
    }

    @Override
    public void remove() {
        System.out.println("Removing employee: " + name);
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class OrgMember {
public:
    virtual int getSalary() = 0;
    virtual void printStructure(const string& indent) = 0;
    virtual void remove() = 0;
    virtual ~OrgMember() = default;
};

class Employee : public OrgMember {
    string name;
    int salary;
public:
    Employee(string name, int salary) : name(name), salary(salary) {}

    int getSalary() override { return salary; }

    void printStructure(const string& indent) override {
        cout << indent << "- " << name << " ($" << salary << ")" << endl;
    }

    void remove() override {
        cout << "Removing employee: " << name << endl;
    }
};

int main() {
    Employee emp("Developer 1", 80000);
    emp.printStructure("");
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
        OrgMember emp = new Employee("Developer 1", 80000);
        emp.PrintStructure("");
    }
}

interface OrgMember
{
    int GetSalary();
    void PrintStructure(string indent);
    void Remove();
}

class Employee : OrgMember
{
    private readonly string name;
    private readonly int salary;

    public Employee(string name, int salary)
    {
        this.name = name;
        this.salary = salary;
    }

    public int GetSalary()
    {
        return salary;
    }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + "- " + name + " ($" + salary + ")");
    }

    public void Remove()
    {
        Console.WriteLine("Removing employee: " + name);
    }
}

```

**go**

```go
package main

import "fmt"

type OrgMember interface {
	GetSalary() int
	PrintStructure(indent string)
	Remove()
}

type Employee struct {
	name   string
	salary int
}

func NewEmployee(name string, salary int) *Employee {
	return &Employee{name: name, salary: salary}
}

func (e *Employee) GetSalary() int {
	return e.salary
}

func (e *Employee) PrintStructure(indent string) {
	fmt.Printf("%s- %s ($%d)\n", indent, e.name, e.salary)
}

func (e *Employee) Remove() {
	fmt.Println("Removing employee: " + e.name)
}

func main() {
	var emp OrgMember = NewEmployee("Developer 1", 80000)
	emp.PrintStructure("")
}

```

##### Step 3: Create the Composite Class `Manager`

A manager holds a list of `OrgMember` reports and implements every operation by delegating down to them. No `instanceof`, no casting just pure polymorphism.

**javascript**

```javascript
class Manager implements OrgMember {
    private final String name;
    private final List<OrgMember> reports = new ArrayList<>();

    public Manager(String name) {
        this.name = name;
    }

    public void addMember(OrgMember member) {
        reports.add(member);
    }

    public void removeMember(OrgMember member) {
        reports.remove(member);
    }

    @Override
    public int getSalary() {
        int total = 0;
        for (OrgMember member : reports) {
            total += member.getSalary();
        }
        return total;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "+ " + name + " [Manager]");
        for (OrgMember member : reports) {
            member.printStructure(indent + "  ");
        }
    }

    @Override
    public void remove() {
        for (OrgMember member : reports) {
            member.remove();
        }
        System.out.println("Removing manager: " + name);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class OrgMember(ABC):
    @abstractmethod
    def get_salary(self):
        pass

    @abstractmethod
    def print_structure(self, indent):
        pass

    @abstractmethod
    def remove(self):
        pass


class Employee(OrgMember):
    def __init__(self, name, salary):
        self.name = name
        self.salary = salary

    def get_salary(self):
        return self.salary

    def print_structure(self, indent):
        print(f"{indent}- {self.name} (${self.salary})")

    def remove(self):
        print(f"Removing employee: {self.name}")


class Manager(OrgMember):
    def __init__(self, name):
        self.name = name
        self.reports = []

    def add_member(self, member):
        self.reports.append(member)

    def remove_member(self, member):
        self.reports.remove(member)

    def get_salary(self):
        total = 0
        for member in self.reports:
            total += member.get_salary()
        return total

    def print_structure(self, indent):
        print(f"{indent}+ {self.name} [Manager]")
        for member in self.reports:
            member.print_structure(indent + "  ")

    def remove(self):
        for member in self.reports:
            member.remove()
        print(f"Removing manager: {self.name}")


if __name__ == "__main__":
    dev1 = Employee("Developer 1", 80000)
    dev2 = Employee("Developer 2", 75000)

    eng_manager = Manager("Engineering Manager")
    eng_manager.add_member(dev1)
    eng_manager.add_member(dev2)

    eng_manager.print_structure("")
    print(f"Total: ${eng_manager.get_salary()}")
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        OrgMember dev1 = new Employee("Developer 1", 80000);
        OrgMember dev2 = new Employee("Developer 2", 75000);

        Manager engManager = new Manager("Engineering Manager");
        engManager.addMember(dev1);
        engManager.addMember(dev2);

        engManager.printStructure("");
        System.out.println("Total: $" + engManager.getSalary());
    }
}

interface OrgMember {
    int getSalary();
    void printStructure(String indent);
    void remove();
}

class Employee implements OrgMember {
    private final String name;
    private final int salary;

    public Employee(String name, int salary) {
        this.name = name;
        this.salary = salary;
    }

    @Override
    public int getSalary() {
        return salary;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "- " + name + " ($" + salary + ")");
    }

    @Override
    public void remove() {
        System.out.println("Removing employee: " + name);
    }
}

class Manager implements OrgMember {
    private final String name;
    private final List<OrgMember> reports = new ArrayList<>();

    public Manager(String name) {
        this.name = name;
    }

    public void addMember(OrgMember member) {
        reports.add(member);
    }

    public void removeMember(OrgMember member) {
        reports.remove(member);
    }

    @Override
    public int getSalary() {
        int total = 0;
        for (OrgMember member : reports) {
            total += member.getSalary();
        }
        return total;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "+ " + name + " [Manager]");
        for (OrgMember member : reports) {
            member.printStructure(indent + "  ");
        }
    }

    @Override
    public void remove() {
        for (OrgMember member : reports) {
            member.remove();
        }
        System.out.println("Removing manager: " + name);
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class OrgMember {
public:
    virtual int getSalary() = 0;
    virtual void printStructure(const string& indent) = 0;
    virtual void remove() = 0;
    virtual ~OrgMember() = default;
};

class Employee : public OrgMember {
    string name;
    int salary;
public:
    Employee(string name, int salary) : name(name), salary(salary) {}

    int getSalary() override { return salary; }

    void printStructure(const string& indent) override {
        cout << indent << "- " << name << " ($" << salary << ")" << endl;
    }

    void remove() override {
        cout << "Removing employee: " << name << endl;
    }
};

class Manager : public OrgMember {
    string name;
    vector<OrgMember*> reports;
public:
    Manager(string name) : name(name) {}

    void addMember(OrgMember* member) { reports.push_back(member); }
    void removeMember(OrgMember* member) {
        reports.erase(std::remove(reports.begin(), reports.end(), member), reports.end());
    }

    int getSalary() override {
        int total = 0;
        for (auto member : reports) total += member->getSalary();
        return total;
    }

    void printStructure(const string& indent) override {
        cout << indent << "+ " << name << " [Manager]" << endl;
        for (auto member : reports) member->printStructure(indent + "  ");
    }

    void remove() override {
        for (auto member : reports) member->remove();
        cout << "Removing manager: " << name << endl;
    }
};

int main() {
    Employee dev1("Developer 1", 80000);
    Employee dev2("Developer 2", 75000);

    Manager engManager("Engineering Manager");
    engManager.addMember(&dev1);
    engManager.addMember(&dev2);

    engManager.printStructure("");
    cout << "Total: $" << engManager.getSalary() << endl;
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
        OrgMember dev1 = new Employee("Developer 1", 80000);
        OrgMember dev2 = new Employee("Developer 2", 75000);

        Manager engManager = new Manager("Engineering Manager");
        engManager.AddMember(dev1);
        engManager.AddMember(dev2);

        engManager.PrintStructure("");
        Console.WriteLine("Total: $" + engManager.GetSalary());
    }
}

interface OrgMember
{
    int GetSalary();
    void PrintStructure(string indent);
    void Remove();
}

class Employee : OrgMember
{
    private readonly string name;
    private readonly int salary;

    public Employee(string name, int salary)
    {
        this.name = name;
        this.salary = salary;
    }

    public int GetSalary()
    {
        return salary;
    }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + "- " + name + " ($" + salary + ")");
    }

    public void Remove()
    {
        Console.WriteLine("Removing employee: " + name);
    }
}

class Manager : OrgMember
{
    private readonly string name;
    private readonly List<OrgMember> reports = new List<OrgMember>();

    public Manager(string name)
    {
        this.name = name;
    }

    public void AddMember(OrgMember member)
    {
        reports.Add(member);
    }

    public void RemoveMember(OrgMember member)
    {
        reports.Remove(member);
    }

    public int GetSalary()
    {
        int total = 0;
        foreach (OrgMember member in reports)
        {
            total += member.GetSalary();
        }
        return total;
    }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + "+ " + name + " [Manager]");
        foreach (OrgMember member in reports)
        {
            member.PrintStructure(indent + "  ");
        }
    }

    public void Remove()
    {
        foreach (OrgMember member in reports)
        {
            member.Remove();
        }
        Console.WriteLine("Removing manager: " + name);
    }
}

```

**go**

```go
package main

import "fmt"

type OrgMember interface {
	GetSalary() int
	PrintStructure(indent string)
	Remove()
}

type Employee struct {
	name   string
	salary int
}

func NewEmployee(name string, salary int) *Employee {
	return &Employee{name: name, salary: salary}
}

func (e *Employee) GetSalary() int {
	return e.salary
}

func (e *Employee) PrintStructure(indent string) {
	fmt.Printf("%s- %s ($%d)\n", indent, e.name, e.salary)
}

func (e *Employee) Remove() {
	fmt.Println("Removing employee: " + e.name)
}

type Manager struct {
	name    string
	reports []OrgMember
}

func NewManager(name string) *Manager {
	return &Manager{name: name}
}

func (m *Manager) AddMember(member OrgMember) {
	m.reports = append(m.reports, member)
}

func (m *Manager) RemoveMember(member OrgMember) {
	for i, r := range m.reports {
		if r == member {
			m.reports = append(m.reports[:i], m.reports[i+1:]...)
			return
		}
	}
}

func (m *Manager) GetSalary() int {
	total := 0
	for _, member := range m.reports {
		total += member.GetSalary()
	}
	return total
}

func (m *Manager) PrintStructure(indent string) {
	fmt.Println(indent + "+ " + m.name + " [Manager]")
	for _, member := range m.reports {
		member.PrintStructure(indent + "  ")
	}
}

func (m *Manager) Remove() {
	for _, member := range m.reports {
		member.Remove()
	}
	fmt.Println("Removing manager: " + m.name)
}

func main() {
	var dev1 OrgMember = NewEmployee("Developer 1", 80000)
	var dev2 OrgMember = NewEmployee("Developer 2", 75000)

	engManager := NewManager("Engineering Manager")
	engManager.AddMember(dev1)
	engManager.AddMember(dev2)

	engManager.PrintStructure("")
	fmt.Printf("Total: $%d\n", engManager.GetSalary())
}

```

Notice the difference from the naive approach. There is not a single`instanceof`check anywhere. The`Manager`simply calls`getSalary()`on each report. Polymorphism takes care of the rest whether the report is an`Employee`or another`Manager`, the right implementation runs automatically.

#### Step 4: Client Code

**javascript**

```javascript
public class OrgChartApp {
    public static void main(String[] args) {
        OrgMember dev1 = new Employee("Developer 1", 80000);
        OrgMember dev2 = new Employee("Developer 2", 75000);
        OrgMember rep1 = new Employee("Sales Rep 1", 60000);
        OrgMember rep2 = new Employee("Sales Rep 2", 55000);

        Manager engManager = new Manager("Engineering Manager");
        engManager.addMember(dev1);
        engManager.addMember(dev2);

        Manager salesManager = new Manager("Sales Manager");
        salesManager.addMember(rep1);
        salesManager.addMember(rep2);

        Manager ceo = new Manager("CEO");
        ceo.addMember(engManager);
        ceo.addMember(salesManager);

        System.out.println("---- Org Structure ----");
        ceo.printStructure("");

        System.out.println("\nTotal Payroll: $" + ceo.getSalary());

        System.out.println("\n---- Removing All ----");
        ceo.remove();
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class OrgMember(ABC):
    @abstractmethod
    def get_salary(self):
        pass

    @abstractmethod
    def print_structure(self, indent):
        pass

    @abstractmethod
    def remove(self):
        pass


class Employee(OrgMember):
    def __init__(self, name, salary):
        self.name = name
        self.salary = salary

    def get_salary(self):
        return self.salary

    def print_structure(self, indent):
        print(f"{indent}- {self.name} (${self.salary})")

    def remove(self):
        print(f"Removing employee: {self.name}")


class Manager(OrgMember):
    def __init__(self, name):
        self.name = name
        self.reports = []

    def add_member(self, member):
        self.reports.append(member)

    def remove_member(self, member):
        self.reports.remove(member)

    def get_salary(self):
        total = 0
        for member in self.reports:
            total += member.get_salary()
        return total

    def print_structure(self, indent):
        print(f"{indent}+ {self.name} [Manager]")
        for member in self.reports:
            member.print_structure(indent + "  ")

    def remove(self):
        for member in self.reports:
            member.remove()
        print(f"Removing manager: {self.name}")


if __name__ == "__main__":
    dev1 = Employee("Developer 1", 80000)
    dev2 = Employee("Developer 2", 75000)
    rep1 = Employee("Sales Rep 1", 60000)
    rep2 = Employee("Sales Rep 2", 55000)

    eng_manager = Manager("Engineering Manager")
    eng_manager.add_member(dev1)
    eng_manager.add_member(dev2)

    sales_manager = Manager("Sales Manager")
    sales_manager.add_member(rep1)
    sales_manager.add_member(rep2)

    ceo = Manager("CEO")
    ceo.add_member(eng_manager)
    ceo.add_member(sales_manager)

    print("---- Org Structure ----")
    ceo.print_structure("")

    print(f"\nTotal Payroll: ${ceo.get_salary()}")

    print("\n---- Removing All ----")
    ceo.remove()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        OrgMember dev1 = new Employee("Developer 1", 80000);
        OrgMember dev2 = new Employee("Developer 2", 75000);
        OrgMember rep1 = new Employee("Sales Rep 1", 60000);
        OrgMember rep2 = new Employee("Sales Rep 2", 55000);

        Manager engManager = new Manager("Engineering Manager");
        engManager.addMember(dev1);
        engManager.addMember(dev2);

        Manager salesManager = new Manager("Sales Manager");
        salesManager.addMember(rep1);
        salesManager.addMember(rep2);

        Manager ceo = new Manager("CEO");
        ceo.addMember(engManager);
        ceo.addMember(salesManager);

        System.out.println("---- Org Structure ----");
        ceo.printStructure("");

        System.out.println("\nTotal Payroll: $" + ceo.getSalary());

        System.out.println("\n---- Removing All ----");
        ceo.remove();
    }
}

interface OrgMember {
    int getSalary();
    void printStructure(String indent);
    void remove();
}

class Employee implements OrgMember {
    private final String name;
    private final int salary;

    public Employee(String name, int salary) {
        this.name = name;
        this.salary = salary;
    }

    @Override
    public int getSalary() {
        return salary;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "- " + name + " ($" + salary + ")");
    }

    @Override
    public void remove() {
        System.out.println("Removing employee: " + name);
    }
}

class Manager implements OrgMember {
    private final String name;
    private final List<OrgMember> reports = new ArrayList<>();

    public Manager(String name) {
        this.name = name;
    }

    public void addMember(OrgMember member) {
        reports.add(member);
    }

    public void removeMember(OrgMember member) {
        reports.remove(member);
    }

    @Override
    public int getSalary() {
        int total = 0;
        for (OrgMember member : reports) {
            total += member.getSalary();
        }
        return total;
    }

    @Override
    public void printStructure(String indent) {
        System.out.println(indent + "+ " + name + " [Manager]");
        for (OrgMember member : reports) {
            member.printStructure(indent + "  ");
        }
    }

    @Override
    public void remove() {
        for (OrgMember member : reports) {
            member.remove();
        }
        System.out.println("Removing manager: " + name);
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class OrgMember {
public:
    virtual int getSalary() = 0;
    virtual void printStructure(const string& indent) = 0;
    virtual void remove() = 0;
    virtual ~OrgMember() = default;
};

class Employee : public OrgMember {
    string name;
    int salary;
public:
    Employee(string name, int salary) : name(name), salary(salary) {}

    int getSalary() override { return salary; }

    void printStructure(const string& indent) override {
        cout << indent << "- " << name << " ($" << salary << ")" << endl;
    }

    void remove() override {
        cout << "Removing employee: " << name << endl;
    }
};

class Manager : public OrgMember {
    string name;
    vector<OrgMember*> reports;
public:
    Manager(string name) : name(name) {}

    void addMember(OrgMember* member) { reports.push_back(member); }
    void removeMember(OrgMember* member) {
        reports.erase(std::remove(reports.begin(), reports.end(), member), reports.end());
    }

    int getSalary() override {
        int total = 0;
        for (auto member : reports) total += member->getSalary();
        return total;
    }

    void printStructure(const string& indent) override {
        cout << indent << "+ " << name << " [Manager]" << endl;
        for (auto member : reports) member->printStructure(indent + "  ");
    }

    void remove() override {
        for (auto member : reports) member->remove();
        cout << "Removing manager: " << name << endl;
    }
};

int main() {
    Employee dev1("Developer 1", 80000);
    Employee dev2("Developer 2", 75000);
    Employee rep1("Sales Rep 1", 60000);
    Employee rep2("Sales Rep 2", 55000);

    Manager engManager("Engineering Manager");
    engManager.addMember(&dev1);
    engManager.addMember(&dev2);

    Manager salesManager("Sales Manager");
    salesManager.addMember(&rep1);
    salesManager.addMember(&rep2);

    Manager ceo("CEO");
    ceo.addMember(&engManager);
    ceo.addMember(&salesManager);

    cout << "---- Org Structure ----" << endl;
    ceo.printStructure("");

    cout << endl << "Total Payroll: $" << ceo.getSalary() << endl;

    cout << endl << "---- Removing All ----" << endl;
    ceo.remove();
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
        OrgMember dev1 = new Employee("Developer 1", 80000);
        OrgMember dev2 = new Employee("Developer 2", 75000);
        OrgMember rep1 = new Employee("Sales Rep 1", 60000);
        OrgMember rep2 = new Employee("Sales Rep 2", 55000);

        Manager engManager = new Manager("Engineering Manager");
        engManager.AddMember(dev1);
        engManager.AddMember(dev2);

        Manager salesManager = new Manager("Sales Manager");
        salesManager.AddMember(rep1);
        salesManager.AddMember(rep2);

        Manager ceo = new Manager("CEO");
        ceo.AddMember(engManager);
        ceo.AddMember(salesManager);

        Console.WriteLine("---- Org Structure ----");
        ceo.PrintStructure("");

        Console.WriteLine("\nTotal Payroll: $" + ceo.GetSalary());

        Console.WriteLine("\n---- Removing All ----");
        ceo.Remove();
    }
}

interface OrgMember
{
    int GetSalary();
    void PrintStructure(string indent);
    void Remove();
}

class Employee : OrgMember
{
    private readonly string name;
    private readonly int salary;

    public Employee(string name, int salary)
    {
        this.name = name;
        this.salary = salary;
    }

    public int GetSalary()
    {
        return salary;
    }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + "- " + name + " ($" + salary + ")");
    }

    public void Remove()
    {
        Console.WriteLine("Removing employee: " + name);
    }
}

class Manager : OrgMember
{
    private readonly string name;
    private readonly List<OrgMember> reports = new List<OrgMember>();

    public Manager(string name)
    {
        this.name = name;
    }

    public void AddMember(OrgMember member)
    {
        reports.Add(member);
    }

    public void RemoveMember(OrgMember member)
    {
        reports.Remove(member);
    }

    public int GetSalary()
    {
        int total = 0;
        foreach (OrgMember member in reports)
        {
            total += member.GetSalary();
        }
        return total;
    }

    public void PrintStructure(string indent)
    {
        Console.WriteLine(indent + "+ " + name + " [Manager]");
        foreach (OrgMember member in reports)
        {
            member.PrintStructure(indent + "  ");
        }
    }

    public void Remove()
    {
        foreach (OrgMember member in reports)
        {
            member.Remove();
        }
        Console.WriteLine("Removing manager: " + name);
    }
}

```

**go**

```go
package main

import "fmt"

type OrgMember interface {
	GetSalary() int
	PrintStructure(indent string)
	Remove()
}

type Employee struct {
	name   string
	salary int
}

func NewEmployee(name string, salary int) *Employee {
	return &Employee{name: name, salary: salary}
}

func (e *Employee) GetSalary() int {
	return e.salary
}

func (e *Employee) PrintStructure(indent string) {
	fmt.Printf("%s- %s ($%d)\n", indent, e.name, e.salary)
}

func (e *Employee) Remove() {
	fmt.Println("Removing employee: " + e.name)
}

type Manager struct {
	name    string
	reports []OrgMember
}

func NewManager(name string) *Manager {
	return &Manager{name: name}
}

func (m *Manager) AddMember(member OrgMember) {
	m.reports = append(m.reports, member)
}

func (m *Manager) RemoveMember(member OrgMember) {
	for i, r := range m.reports {
		if r == member {
			m.reports = append(m.reports[:i], m.reports[i+1:]...)
			return
		}
	}
}

func (m *Manager) GetSalary() int {
	total := 0
	for _, member := range m.reports {
		total += member.GetSalary()
	}
	return total
}

func (m *Manager) PrintStructure(indent string) {
	fmt.Println(indent + "+ " + m.name + " [Manager]")
	for _, member := range m.reports {
		member.PrintStructure(indent + "  ")
	}
}

func (m *Manager) Remove() {
	for _, member := range m.reports {
		member.Remove()
	}
	fmt.Println("Removing manager: " + m.name)
}

func main() {
	var dev1 OrgMember = NewEmployee("Developer 1", 80000)
	var dev2 OrgMember = NewEmployee("Developer 2", 75000)
	var rep1 OrgMember = NewEmployee("Sales Rep 1", 60000)
	var rep2 OrgMember = NewEmployee("Sales Rep 2", 55000)

	engManager := NewManager("Engineering Manager")
	engManager.AddMember(dev1)
	engManager.AddMember(dev2)

	salesManager := NewManager("Sales Manager")
	salesManager.AddMember(rep1)
	salesManager.AddMember(rep2)

	ceo := NewManager("CEO")
	ceo.AddMember(engManager)
	ceo.AddMember(salesManager)

	fmt.Println("---- Org Structure ----")
	ceo.PrintStructure("")

	fmt.Printf("\nTotal Payroll: $%d\n", ceo.GetSalary())

	fmt.Println("\n---- Removing All ----")
	ceo.Remove()
}

```

Output

**java**

```java
---- Org Structure ----
+ CEO [Manager]
  + Engineering Manager [Manager]
    - Developer 1 ($80000)
    - Developer 2 ($75000)
  + Sales Manager [Manager]
    - Sales Rep 1 ($60000)
    - Sales Rep 2 ($55000)

Total Payroll: $270000

---- Removing All ----
Removing employee: Developer 1
Removing employee: Developer 2
Removing manager: Engineering Manager
Removing employee: Sales Rep 1
Removing employee: Sales Rep 2
Removing manager: Sales Manager
Removing manager: CEO
```

#### 

#### What We Achieved

- **Unified treatment** Employees and managers share one interface, polymorphism does all the work
- **Clean recursion** Zero `instanceof` checks, zero casting anywhere in the tree
- **Scalability** Adding deeper nesting like a VP layer requires zero changes to existing code
- **Maintainability** New member types like `Contractor` or `Intern` plug in without touching anything
- **Extensibility** New operations can be added through interface extension without breaking the tree

---

## 5. Practical Example: University Hierarchy

To see the Composite pattern in a completely different setting, let's model a university structure. A `UniversityComponent`interface is shared by `Professor` (leaf) and `Department` (composite). Departments can contain professors and other departments, forming a tree that represents the entire university.

The system supports three operations: `getBudget()` computes the total budget for a node and everything beneath it, `getHeadcount()` counts all people in that branch, and `printHierarchy()` displays the structure with indentation.

![image.png](../images/composite/1778245785986-26e6cc80.png)

**javascript**

```javascript
import java.util.*;

interface UniversityComponent {
    int getBudget();
    int getHeadcount();
    void printHierarchy(String indent);
}

class Professor implements UniversityComponent {
    private final String name;
    private final String role;
    private final int budget;

    public Professor(String name, String role, int budget) {
        this.name = name;
        this.role = role;
        this.budget = budget;
    }

    @Override
    public int getBudget() { return budget; }

    @Override
    public int getHeadcount() { return 1; }

    @Override
    public void printHierarchy(String indent) {
        System.out.println(indent + "- " + name + " (" + role + ", $" + budget + ")");
    }
}

class Department implements UniversityComponent {
    private final String name;
    private final String role;
    private final int budget;
    private final List<UniversityComponent> members = new ArrayList<>();

    public Department(String name, String role, int budget) {
        this.name = name;
        this.role = role;
        this.budget = budget;
    }

    public void addMember(UniversityComponent member) { members.add(member); }

    public void removeMember(UniversityComponent member) { members.remove(member); }

    @Override
    public int getBudget() {
        int total = budget;
        for (UniversityComponent member : members) {
            total += member.getBudget();
        }
        return total;
    }

    @Override
    public int getHeadcount() {
        int count = 1;
        for (UniversityComponent member : members) {
            count += member.getHeadcount();
        }
        return count;
    }

    @Override
    public void printHierarchy(String indent) {
        System.out.println(indent + "+ " + name + " (" + role + ", $" + budget + ")");
        for (UniversityComponent member : members) {
            member.printHierarchy(indent + "  ");
        }
    }
}

public class UniversityApp {
    public static void main(String[] args) {
        Professor p1 = new Professor("Alice", "Senior Lecturer", 90000);
        Professor p2 = new Professor("Bob", "Lecturer", 75000);
        Professor p3 = new Professor("Charlie", "Researcher", 70000);
        Professor p4 = new Professor("Diana", "Lab Director", 95000);

        Department csTeam = new Department("CS Team", "Team Lead", 110000);
        csTeam.addMember(p1);
        csTeam.addMember(p2);

        Department engFaculty = new Department("Engineering Faculty", "Dean", 160000);
        engFaculty.addMember(csTeam);
        engFaculty.addMember(p3);

        Department scienceFaculty = new Department("Science Faculty", "Dean", 150000);
        scienceFaculty.addMember(p4);

        Department rector = new Department("Rector Office", "Rector", 250000);
        rector.addMember(engFaculty);
        rector.addMember(scienceFaculty);

        System.out.println("---- University Structure ----");
        rector.printHierarchy("");

        System.out.println("\nTotal Budget: $" + rector.getBudget());
        System.out.println("Total Headcount: " + rector.getHeadcount());

        System.out.println("\nEngineering Budget: $" + engFaculty.getBudget());
        System.out.println("Engineering Headcount: " + engFaculty.getHeadcount());
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class UniversityComponent(ABC):
    @abstractmethod
    def get_budget(self):
        pass

    @abstractmethod
    def get_headcount(self):
        pass

    @abstractmethod
    def print_hierarchy(self, indent):
        pass


class Professor(UniversityComponent):
    def __init__(self, name, role, budget):
        self.name = name
        self.role = role
        self.budget = budget

    def get_budget(self):
        return self.budget

    def get_headcount(self):
        return 1

    def print_hierarchy(self, indent):
        print(f"{indent}- {self.name} ({self.role}, ${self.budget})")


class Department(UniversityComponent):
    def __init__(self, name, role, budget):
        self.name = name
        self.role = role
        self.budget = budget
        self.members = []

    def add_member(self, member):
        self.members.append(member)

    def remove_member(self, member):
        self.members.remove(member)

    def get_budget(self):
        total = self.budget
        for member in self.members:
            total += member.get_budget()
        return total

    def get_headcount(self):
        count = 1
        for member in self.members:
            count += member.get_headcount()
        return count

    def print_hierarchy(self, indent):
        print(f"{indent}+ {self.name} ({self.role}, ${self.budget})")
        for member in self.members:
            member.print_hierarchy(indent + "  ")


if __name__ == "__main__":
    p1 = Professor("Alice", "Senior Lecturer", 90000)
    p2 = Professor("Bob", "Lecturer", 75000)
    p3 = Professor("Charlie", "Researcher", 70000)
    p4 = Professor("Diana", "Lab Director", 95000)

    cs_team = Department("CS Team", "Team Lead", 110000)
    cs_team.add_member(p1)
    cs_team.add_member(p2)

    eng_faculty = Department("Engineering Faculty", "Dean", 160000)
    eng_faculty.add_member(cs_team)
    eng_faculty.add_member(p3)

    science_faculty = Department("Science Faculty", "Dean", 150000)
    science_faculty.add_member(p4)

    rector = Department("Rector Office", "Rector", 250000)
    rector.add_member(eng_faculty)
    rector.add_member(science_faculty)

    print("---- University Structure ----")
    rector.print_hierarchy("")

    print(f"\nTotal Budget: ${rector.get_budget()}")
    print(f"Total Headcount: {rector.get_headcount()}")

    print(f"\nEngineering Budget: ${eng_faculty.get_budget()}")
    print(f"Engineering Headcount: {eng_faculty.get_headcount()}")
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Professor p1 = new Professor("Alice", "Senior Lecturer", 90000);
        Professor p2 = new Professor("Bob", "Lecturer", 75000);
        Professor p3 = new Professor("Charlie", "Researcher", 70000);
        Professor p4 = new Professor("Diana", "Lab Director", 95000);

        Department csTeam = new Department("CS Team", "Team Lead", 110000);
        csTeam.addMember(p1);
        csTeam.addMember(p2);

        Department engFaculty = new Department("Engineering Faculty", "Dean", 160000);
        engFaculty.addMember(csTeam);
        engFaculty.addMember(p3);

        Department scienceFaculty = new Department("Science Faculty", "Dean", 150000);
        scienceFaculty.addMember(p4);

        Department rector = new Department("Rector Office", "Rector", 250000);
        rector.addMember(engFaculty);
        rector.addMember(scienceFaculty);

        System.out.println("---- University Structure ----");
        rector.printHierarchy("");

        System.out.println("\nTotal Budget: $" + rector.getBudget());
        System.out.println("Total Headcount: " + rector.getHeadcount());

        System.out.println("\nEngineering Budget: $" + engFaculty.getBudget());
        System.out.println("Engineering Headcount: " + engFaculty.getHeadcount());
    }
}

interface UniversityComponent {
    int getBudget();
    int getHeadcount();
    void printHierarchy(String indent);
}

class Professor implements UniversityComponent {
    private final String name;
    private final String role;
    private final int budget;

    public Professor(String name, String role, int budget) {
        this.name = name;
        this.role = role;
        this.budget = budget;
    }

    @Override
    public int getBudget() { return budget; }

    @Override
    public int getHeadcount() { return 1; }

    @Override
    public void printHierarchy(String indent) {
        System.out.println(indent + "- " + name + " (" + role + ", $" + budget + ")");
    }
}

class Department implements UniversityComponent {
    private final String name;
    private final String role;
    private final int budget;
    private final List<UniversityComponent> members = new ArrayList<>();

    public Department(String name, String role, int budget) {
        this.name = name;
        this.role = role;
        this.budget = budget;
    }

    public void addMember(UniversityComponent member) { members.add(member); }

    public void removeMember(UniversityComponent member) { members.remove(member); }

    @Override
    public int getBudget() {
        int total = budget;
        for (UniversityComponent member : members) {
            total += member.getBudget();
        }
        return total;
    }

    @Override
    public int getHeadcount() {
        int count = 1;
        for (UniversityComponent member : members) {
            count += member.getHeadcount();
        }
        return count;
    }

    @Override
    public void printHierarchy(String indent) {
        System.out.println(indent + "+ " + name + " (" + role + ", $" + budget + ")");
        for (UniversityComponent member : members) {
            member.printHierarchy(indent + "  ");
        }
    }
}

```

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class UniversityComponent {
public:
    virtual int getBudget() = 0;
    virtual int getHeadcount() = 0;
    virtual void printHierarchy(const string& indent) = 0;
    virtual ~UniversityComponent() = default;
};

class Professor : public UniversityComponent {
    string name;
    string role;
    int budget;
public:
    Professor(string name, string role, int budget) : name(name), role(role), budget(budget) {}

    int getBudget() override { return budget; }
    int getHeadcount() override { return 1; }

    void printHierarchy(const string& indent) override {
        cout << indent << "- " << name << " (" << role << ", $" << budget << ")" << endl;
    }
};

class Department : public UniversityComponent {
    string name;
    string role;
    int budget;
    vector<UniversityComponent*> members;
public:
    Department(string name, string role, int budget) : name(name), role(role), budget(budget) {}

    void addMember(UniversityComponent* member) { members.push_back(member); }
    void removeMember(UniversityComponent* member) {
        members.erase(std::remove(members.begin(), members.end(), member), members.end());
    }

    int getBudget() override {
        int total = budget;
        for (auto member : members) total += member->getBudget();
        return total;
    }

    int getHeadcount() override {
        int count = 1;
        for (auto member : members) count += member->getHeadcount();
        return count;
    }

    void printHierarchy(const string& indent) override {
        cout << indent << "+ " << name << " (" << role << ", $" << budget << ")" << endl;
        for (auto member : members) member->printHierarchy(indent + "  ");
    }
};

int main() {
    Professor p1("Alice", "Senior Lecturer", 90000);
    Professor p2("Bob", "Lecturer", 75000);
    Professor p3("Charlie", "Researcher", 70000);
    Professor p4("Diana", "Lab Director", 95000);

    Department csTeam("CS Team", "Team Lead", 110000);
    csTeam.addMember(&p1);
    csTeam.addMember(&p2);

    Department engFaculty("Engineering Faculty", "Dean", 160000);
    engFaculty.addMember(&csTeam);
    engFaculty.addMember(&p3);

    Department scienceFaculty("Science Faculty", "Dean", 150000);
    scienceFaculty.addMember(&p4);

    Department rector("Rector Office", "Rector", 250000);
    rector.addMember(&engFaculty);
    rector.addMember(&scienceFaculty);

    cout << "---- University Structure ----" << endl;
    rector.printHierarchy("");

    cout << endl << "Total Budget: $" << rector.getBudget() << endl;
    cout << "Total Headcount: " << rector.getHeadcount() << endl;

    cout << endl << "Engineering Budget: $" << engFaculty.getBudget() << endl;
    cout << "Engineering Headcount: " << engFaculty.getHeadcount() << endl;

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
        Professor p1 = new Professor("Alice", "Senior Lecturer", 90000);
        Professor p2 = new Professor("Bob", "Lecturer", 75000);
        Professor p3 = new Professor("Charlie", "Researcher", 70000);
        Professor p4 = new Professor("Diana", "Lab Director", 95000);

        Department csTeam = new Department("CS Team", "Team Lead", 110000);
        csTeam.AddMember(p1);
        csTeam.AddMember(p2);

        Department engFaculty = new Department("Engineering Faculty", "Dean", 160000);
        engFaculty.AddMember(csTeam);
        engFaculty.AddMember(p3);

        Department scienceFaculty = new Department("Science Faculty", "Dean", 150000);
        scienceFaculty.AddMember(p4);

        Department rector = new Department("Rector Office", "Rector", 250000);
        rector.AddMember(engFaculty);
        rector.AddMember(scienceFaculty);

        Console.WriteLine("---- University Structure ----");
        rector.PrintHierarchy("");

        Console.WriteLine("\nTotal Budget: $" + rector.GetBudget());
        Console.WriteLine("Total Headcount: " + rector.GetHeadcount());

        Console.WriteLine("\nEngineering Budget: $" + engFaculty.GetBudget());
        Console.WriteLine("Engineering Headcount: " + engFaculty.GetHeadcount());
    }
}

interface UniversityComponent
{
    int GetBudget();
    int GetHeadcount();
    void PrintHierarchy(string indent);
}

class Professor : UniversityComponent
{
    private readonly string name;
    private readonly string role;
    private readonly int budget;

    public Professor(string name, string role, int budget)
    {
        this.name = name;
        this.role = role;
        this.budget = budget;
    }

    public int GetBudget() { return budget; }

    public int GetHeadcount() { return 1; }

    public void PrintHierarchy(string indent)
    {
        Console.WriteLine(indent + "- " + name + " (" + role + ", $" + budget + ")");
    }
}

class Department : UniversityComponent
{
    private readonly string name;
    private readonly string role;
    private readonly int budget;
    private readonly List<UniversityComponent> members = new List<UniversityComponent>();

    public Department(string name, string role, int budget)
    {
        this.name = name;
        this.role = role;
        this.budget = budget;
    }

    public void AddMember(UniversityComponent member) { members.Add(member); }

    public void RemoveMember(UniversityComponent member) { members.Remove(member); }

    public int GetBudget()
    {
        int total = budget;
        foreach (UniversityComponent member in members)
        {
            total += member.GetBudget();
        }
        return total;
    }

    public int GetHeadcount()
    {
        int count = 1;
        foreach (UniversityComponent member in members)
        {
            count += member.GetHeadcount();
        }
        return count;
    }

    public void PrintHierarchy(string indent)
    {
        Console.WriteLine(indent + "+ " + name + " (" + role + ", $" + budget + ")");
        foreach (UniversityComponent member in members)
        {
            member.PrintHierarchy(indent + "  ");
        }
    }
}

```

**go**

```go
package main

import "fmt"

type UniversityComponent interface {
	GetBudget() int
	GetHeadcount() int
	PrintHierarchy(indent string)
}

type Professor struct {
	name   string
	role   string
	budget int
}

func NewProfessor(name, role string, budget int) *Professor {
	return &Professor{name: name, role: role, budget: budget}
}

func (p *Professor) GetBudget() int { return p.budget }

func (p *Professor) GetHeadcount() int { return 1 }

func (p *Professor) PrintHierarchy(indent string) {
	fmt.Printf("%s- %s (%s, $%d)\n", indent, p.name, p.role, p.budget)
}

type Department struct {
	name    string
	role    string
	budget  int
	members []UniversityComponent
}

func NewDepartment(name, role string, budget int) *Department {
	return &Department{name: name, role: role, budget: budget}
}

func (d *Department) AddMember(member UniversityComponent) {
	d.members = append(d.members, member)
}

func (d *Department) RemoveMember(member UniversityComponent) {
	for i, m := range d.members {
		if m == member {
			d.members = append(d.members[:i], d.members[i+1:]...)
			return
		}
	}
}

func (d *Department) GetBudget() int {
	total := d.budget
	for _, member := range d.members {
		total += member.GetBudget()
	}
	return total
}

func (d *Department) GetHeadcount() int {
	count := 1
	for _, member := range d.members {
		count += member.GetHeadcount()
	}
	return count
}

func (d *Department) PrintHierarchy(indent string) {
	fmt.Printf("%s+ %s (%s, $%d)\n", indent, d.name, d.role, d.budget)
	for _, member := range d.members {
		member.PrintHierarchy(indent + "  ")
	}
}

func main() {
	p1 := NewProfessor("Alice", "Senior Lecturer", 90000)
	p2 := NewProfessor("Bob", "Lecturer", 75000)
	p3 := NewProfessor("Charlie", "Researcher", 70000)
	p4 := NewProfessor("Diana", "Lab Director", 95000)

	csTeam := NewDepartment("CS Team", "Team Lead", 110000)
	csTeam.AddMember(p1)
	csTeam.AddMember(p2)

	engFaculty := NewDepartment("Engineering Faculty", "Dean", 160000)
	engFaculty.AddMember(csTeam)
	engFaculty.AddMember(p3)

	scienceFaculty := NewDepartment("Science Faculty", "Dean", 150000)
	scienceFaculty.AddMember(p4)

	rector := NewDepartment("Rector Office", "Rector", 250000)
	rector.AddMember(engFaculty)
	rector.AddMember(scienceFaculty)

	fmt.Println("---- University Structure ----")
	rector.PrintHierarchy("")

	fmt.Printf("\nTotal Budget: $%d\n", rector.GetBudget())
	fmt.Println("Total Headcount:", rector.GetHeadcount())

	fmt.Printf("\nEngineering Budget: $%d\n", engFaculty.GetBudget())
	fmt.Println("Engineering Headcount:", engFaculty.GetHeadcount())
}

```

Output

**java**

```java
---- University Structure ----
+ Rector Office (Rector, $250000)
  + Engineering Faculty (Dean, $160000)
    + CS Team (Team Lead, $110000)
      - Alice (Senior Lecturer, $90000)
      - Bob (Lecturer, $75000)
    - Charlie (Researcher, $70000)
  + Science Faculty (Dean, $150000)
    - Diana (Lab Director, $95000)

Total Budget: $1000000
Total Headcount: 7

Engineering Budget: $505000
Engineering Headcount: 4
```

Notice how the same`getBudget()`call works at any level. Calling it on the Rector gives the entire university's spend. Calling it on a single faculty gives just that department's cost. The client code stays identical at every level. That is exactly what makes Composite so powerful the same operation scales effortlessly from a single professor all the way up to the entire institution.
