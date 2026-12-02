# Pure Virtual Functions and Abstract Classes

*C++ › OOP - Polymorphism*

Source: https://algorithmxlr8.io/languages/cpp/module-15-oop-polymorphism/cpp-pure-virtual-functions-and-abstract-classes

Vehicle's honk() from Module 15's earlier topics still had a real generic implementation of its own even though every derived class overrode it anyway. Sometimes a base class genuinely has no sensible default behavior to offer at all and only exists to describe what every derived class must implement. A **pure virtual function** is how C++ expresses exactly that.

---

## 1. Declaring a Pure Virtual Function

A pure virtual function is declared by writing virtual before the function and = 0 right after its parameter list instead of giving it a function body at all. It has no implementation in the base class whatsoever. Every concrete derived class is required to provide its own implementation or the requirement simply passes down to whatever derives from it next.

```cpp
class Shape {
public:
    virtual double area() const = 0; // pure virtual, no body, no default behavior
};

class Circle : public Shape {
public:
    Circle(double r) : radius(r) {}
    double area() const override { return 3.14159 * radius * radius; } // must provide one
    double radius;
};
```

---

## 2. A Class With Any Pure Virtual Function Is Abstract

A class that declares at least one pure virtual function becomes an **abstract class** and C++ will not allow an abstract class to be instantiated directly. Shape above can never be created on its own with Shape myShape but a Circle that actually implements area() can be created normally since it fully satisfies the requirement.

![A Shape abstract class with a pure virtual area function feeding into Circle and Square where main can create a Circle but is blocked from creating a Shape directly](images/cpp-pure-virtual-functions-and-abstract-classes/1788862332892-506399087.png)

*A class with at least one pure virtual function cannot be instantiated directly. Only a fully implementing derived class can be.*

```cpp
#include <iostream>
class Shape {
public:
    virtual ~Shape() {}
    virtual double area() const = 0;
};

class Circle : public Shape {
public:
    Circle(double r) : radius(r) {}
    double area() const override { return 3.14159 * radius * radius; }
    double radius;
};

int main() {
    // Shape myShape; // error, Shape is abstract and cannot be instantiated
    Circle myCircle(5.0); // fine, Circle implements area() so it is concrete
    Shape* shapePtr = &myCircle; // fine, pointers and references to an abstract type are allowed
    std::cout << shapePtr->area() << std::endl;
    return 0;
}
```

---

## 3. Pointers and References to an Abstract Type Are Still Fine

> **What is disallowed is creating an actual object of the abstract type itself**
>
> A Shape pointer or Shape reference pointing at a real Circle or Square object works exactly like the runtime polymorphism examples from the previous topic and is in fact the normal way abstract classes get used in practice. Only Shape myShape; the direct creation of a Shape object itself is what actually fails to compile.

---

## 4. A Derived Class Can Also Stay Abstract

If a derived class does not implement every pure virtual function it inherits that derived class remains abstract too and still cannot be instantiated. This can happen deliberately in a multilevel hierarchy where an intermediate class implements only some of the required functions leaving the rest for whatever eventually derives from it.

```cpp
class Polygon : public Shape {
    // does not implement area(), Polygon stays abstract too
};

int main() {
    // Polygon p; // still an error, area() was never implemented
    return 0;
}
```

---

## 5. An Abstract Class Can Still Have Regular Members

Being abstract does not restrict a class to pure virtual functions only. Shape could still declare an ordinary member variable or a fully implemented non pure member function alongside its pure virtual area(). Every one of those ordinary members still gets inherited by Circle and Square exactly the way single inheritance already covered.

```cpp
class Shape {
public:
    virtual double area() const = 0; // pure virtual
    std::string name = "Shape";       // ordinary member, still inherited normally
    void printName() { std::cout << name << std::endl; } // ordinary function, also inherited
};
```

---

## 6. Abstract Classes as Interfaces

A class made entirely of pure virtual functions with no data members and no other logic works like what other languages call an interface: a pure contract describing what operations must exist without saying anything about how they work. Shape above is close to this already and could be turned into a full interface style class simply by adding a virtual destructor covered in the next topic and nothing else.

| Concept | Can it be instantiated | What it requires from a derived class |
|---|---|---|
| Regular class | Yes | Nothing extra |
| Abstract class | No | An implementation for every pure virtual function to become concrete |

---

## 7. A Second Worked Example: An Abstract Employee Type

An abstract Employee base class with a pure virtual calculatePay function shows the pattern applied outside geometry. HourlyEmployee and SalariedEmployee both implement calculatePay their own way while any code processing a list of employees can call calculatePay uniformly through an Employee pointer.

```cpp
class Employee {
public:
    virtual double calculatePay() const = 0; // pure virtual
    std::string name;
};

class HourlyEmployee : public Employee {
public:
    double hoursWorked, hourlyRate;
    double calculatePay() const override { return hoursWorked * hourlyRate; }
};

class SalariedEmployee : public Employee {
public:
    double annualSalary;
    double calculatePay() const override { return annualSalary / 12.0; }
};
```

---

## 8. A Third Worked Example: A Pure Interface for Serialization

A Serializable class made entirely of pure virtual functions shows the interface style abstract class in its purest form. Any class implementing both toJson and fromJson can be treated as Serializable anywhere that capability is needed regardless of what that class otherwise does.

```cpp
class Serializable {
public:
    virtual std::string toJson() const = 0;
    virtual void fromJson(std::string json) = 0;
    virtual ~Serializable() {} // covered fully in the next topic
};

class UserProfile : public Serializable {
public:
    std::string toJson() const override { return "{ user data }"; }
    void fromJson(std::string json) override { /* parse it */ }
};
```

---

## 9. Common Mistakes with Pure Virtual Functions

- Trying to create an object of an abstract class directly and being confused by the resulting compile error.
- Forgetting to implement even one pure virtual function in a derived class and being surprised that class is still abstract too.
- Assuming an abstract class cannot have any ordinary members or regular functions when it actually can have both alongside its pure virtual ones.
- Writing = 0 without also writing virtual first when both are required together to declare a pure virtual function correctly.

---

## 10. A Fourth Worked Example: A Notification Interface

A Notifiable interface style abstract class shows a second real world contract. EmailAlert and SmsAlert both implement notify their own way while any code needing to fire an alert can call notify through a Notifiable pointer without knowing which delivery mechanism is actually behind it.

```cpp
#include <iostream>
#include <string>
class Notifiable {
public:
    virtual void notify(std::string message) = 0;
    virtual ~Notifiable() {}
};

class EmailAlert : public Notifiable {
public:
    void notify(std::string message) override { std::cout << "Emailing: " << message << std::endl; }
};

class SmsAlert : public Notifiable {
public:
    void notify(std::string message) override { std::cout << "Texting: " << message << std::endl; }
};

int main() {
    Notifiable* alert = new EmailAlert();
    alert->notify("Server down");
    delete alert;
    return 0;
}
```

---

## 11. Why Abstract Classes Pair So Naturally With Hierarchical Inheritance

Module 14's Hierarchical Inheritance topic already noted that a shared base at the top of a family of siblings is a strong candidate for becoming abstract. Shape Employee and Notifiable in this topic are all exactly that pattern in practice, a base that exists purely to guarantee every sibling honors the same contract.

---

## 12. Quick Reference Table for This Topic

| Term | Meaning |
|---|---|
| Pure virtual function | A virtual function declared with = 0 and no body |
| Abstract class | A class with at least one pure virtual function, cannot be instantiated |
| Concrete class | A class that implements every pure virtual function it inherits |
| Interface style class | An abstract class made entirely of pure virtual functions |

---

## 13. A Fifth Worked Example: A Game Character Abstract Base

A GameCharacter abstract class with a pure virtual attack function shows Warrior and Mage each fighting completely differently while a single battle loop can call attack on any GameCharacter pointer without caring which specific class it actually is.

```cpp
#include <iostream>
#include <vector>
class GameCharacter {
public:
    virtual void attack() = 0;
    virtual ~GameCharacter() {}
};

class Warrior : public GameCharacter {
public:
    void attack() override { std::cout << "Swings a sword" << std::endl; }
};

class Mage : public GameCharacter {
public:
    void attack() override { std::cout << "Casts a fireball" << std::endl; }
};

int main() {
    std::vector<GameCharacter*> party;
    party.push_back(new Warrior());
    party.push_back(new Mage());
    for (GameCharacter* c : party) c->attack();
    for (GameCharacter* c : party) delete c;
    return 0;
}
```

---

## 14. Multiple Pure Virtual Functions in One Class

An abstract class is not limited to exactly one pure virtual function. Serializable earlier in this topic already declared two, toJson and fromJson, and every one of them must be implemented before a derived class becomes concrete. A class implementing only some of several pure virtual functions still remains fully abstract.

---

## 15. Testing Understanding With a Short Exercise

A useful way to confirm this topic has landed is sketching a small abstract PaymentProcessor with one pure virtual charge function and two concrete implementations before checking that the abstract base correctly refuses direct instantiation while both concrete versions compile and run normally through a base pointer.

---

## 16. Common Mistakes Revisited With Concrete Fixes

- Writing GameCharacter obj directly and hitting a compile error, the fix is always creating a Warrior or Mage instead and referring to it through a GameCharacter pointer if polymorphism is needed.
- Implementing only toJson on a Serializable subclass and being confused why it still cannot be instantiated, the fix is implementing every pure virtual function the interface declares.

---

## 17. One Sentence Summary Worth Memorizing

A pure virtual function turns a class into a contract that only a fully implementing derived class can actually be built from.

---

## 18. Abstract Classes and the Rest of This Course

Abstract base classes show up again once Module 19 and Module 20 cover the standard library since many of its own internal designs lean on the exact same pure virtual function pattern this topic just introduced. Recognizing the pattern here makes those later encounters feel familiar rather than foreign.

This pattern is worth returning to every time a design starts wanting one base class shared by several genuinely different implementations.

Spotting that shape early tends to save real rework later once several unrelated concrete classes end up needing the exact same contract enforced.

---

## 19. Key Takeaways

- A **pure virtual function** is declared with = 0 instead of a body and has no default implementation in its base class.
- A class with at least one pure virtual function is an **abstract class** and cannot be instantiated directly.
- A concrete derived class must implement every pure virtual function it inherits or it stays abstract itself.
- Pointers and references to an abstract type are allowed and are the normal way abstract classes actually get used.
- An abstract class can still declare ordinary member variables and fully implemented member functions alongside its pure virtual ones.
- A class made entirely of pure virtual functions works like an interface describing a contract without any implementation.
