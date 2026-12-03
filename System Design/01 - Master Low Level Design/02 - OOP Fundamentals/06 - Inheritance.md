# Inheritance

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/inheritance

So far every class you have built (Car, BankAccount, PaymentProcessor) stood alone. But in real systems, many classes are genuinely **variations of a more general idea**: a SavingsAccount is a kind of BankAccount, a Dog is a kind of Animal. **Inheritance** is how you express that relationship directly in code.

---

## 1. Introduction & Why It Matters

**Inheritance** lets one class (the subclass) acquire the fields and methods of another class (the superclass), while adding its own new behavior or changing existing behavior. It models an **IS-A relationship**: a Dog IS-A Animal, a SavingsAccount IS-A BankAccount.

Without inheritance, every similar class would have to rewrite shared behavior from scratch. If SavingsAccount and CurrentAccount both needed deposit() and withdraw(), and neither could inherit from a common BankAccount, you would maintain two separate, duplicate copies of the exact same logic, and any bug fix would need to happen twice.

---

## 2. Real-Life Analogy

![Animal as a general base with Dog and Cat each adding their own specific behavior](../images/inheritance/1784884630960-641382642.png)

Every dog and every cat can eat and sleep, that is what makes them animals. But a dog also barks, and a cat also meows, behavior neither one shares with the other. Dog and Cat both build on top of the general "Animal" idea instead of redefining "eating" from zero.

![Vehicle as a general base with Car and Truck each adding their own specific behavior](../images/inheritance/1784884632933-538516226.png)

A vehicle hierarchy works the same way: every Car and every Truck can start and stop, that is what makes them vehicles. A Car additionally opens a trunk, a Truck additionally loads cargo, specific behavior layered on top of shared, general behavior.

---

## 3. Problem It Solves & Definition

![Duplicated logic across two classes refactored into one shared base class](../images/inheritance/1784884634825-294692922.png)

Inheritance solves the problem of **duplicated logic across closely related classes**. Rather than copy-pasting deposit() and withdraw() into both SavingsAccount and CurrentAccount, both can extend one shared BankAccount that defines that logic exactly once.

> **Definition**
> 
> Inheritance is a mechanism where a new class (the subclass or derived class) acquires the fields and methods of an existing class (the superclass or base class), and may add new members or override existing ones. In simple terms: a subclass gets everything the superclass has, for free, and can build on top of it.

---

## 4. Key Terminology

- **Superclass (or parent/base class):** the more general class being extended.
- **Subclass (or child/derived class):** the more specific class that extends the superclass.
- **extends keyword:** declares that one class inherits from another.
- **IS-A relationship:** the conceptual relationship inheritance models, e.g. "a Dog IS-A Animal."
- **Method overriding:** a subclass providing its own version of a method the superclass already defines.
- **super keyword:** refers to the superclass, used to call its constructor or its version of an overridden method.
- **Single inheritance:** Java allows a class to extend only one superclass directly, unlike some other languages.

---

## 5. Visual Diagram

![Animal as the superclass with Dog extending it, overriding makeSound and adding fetch](../images/inheritance/1784884636697-628385232.png)

Dog gets name and eat() automatically, with zero extra code, simply by extending Animal. It then overrides makeSound() with its own version, and adds a brand new method, fetch(), that Animal does not have at all.

---

## 6. Syntax & Code Example

A subclass declares its relationship with the extends keyword, and calls the superclass’s constructor with super(...):

**java**

```java
public class Main {
    public static void main(String[] args) {
        Dog dog = new Dog("Rex");
        dog.bark();
    }
}

class Animal {
    protected String name;

    public Animal(String name) {
        this.name = name;
    }
}

class Dog extends Animal {
    public Dog(String name) {
        super(name); // must run before anything else in the constructor
    }

    public void bark() {
        System.out.println(name + " says Woof!");
    }
}
```

**python**

```python
class Animal:
    def __init__(self, name):
        self.name = name


class Dog(Animal):
    def __init__(self, name):
        super().__init__(name)  # must run before anything else in the constructor

    def bark(self):
        print(f"{self.name} says Woof!")


if __name__ == "__main__":
    dog = Dog("Rex")
    dog.bark()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Animal {
protected:
    string name;

public:
    Animal(string name) : name(name) {}
};

class Dog : public Animal {
public:
    Dog(string name) : Animal(name) {} // must run before anything else in the constructor

    void bark() {
        cout << name << " says Woof!" << endl;
    }
};

int main() {
    Dog dog("Rex");
    dog.bark();
    return 0;
}
```

**csharp**

```csharp
using System;

class Animal
{
    protected string name;

    public Animal(string name)
    {
        this.name = name;
    }
}

class Dog : Animal
{
    public Dog(string name) : base(name)
    {
    }

    public void Bark()
    {
        Console.WriteLine(name + " says Woof!");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Dog dog = new Dog("Rex");
        dog.Bark();
    }
}
```

**go**

```go
package main

import "fmt"

type Animal struct {
	name string
}

func NewAnimal(name string) Animal {
	return Animal{name: name}
}

type Dog struct {
	Animal
}

func NewDog(name string) *Dog {
	return &Dog{Animal: NewAnimal(name)}
}

func (d *Dog) Bark() {
	fmt.Println(d.name + " says Woof!")
}

func main() {
	dog := NewDog("Rex")
	dog.Bark()
}

```

This example builds an Animal superclass and a Dog subclass that inherits, overrides, and extends it:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Dog dog = new Dog("Rex");

        dog.eat();       // inherited directly from Animal, no need to rewrite it
        dog.makeSound(); // Dog's own overridden version runs, not Animal's
        dog.fetch();     // Dog-only behavior
    }
}

class Animal {
    protected String name; // protected: visible to Animal and any subclass

    public Animal(String name) {
        this.name = name;
    }

    public void eat() {
        System.out.println(name + " is eating");
    }

    public void makeSound() {
        System.out.println(name + " makes a generic animal sound");
    }
}

// Dog IS-A Animal: it inherits everything Animal has, and can add or override
class Dog extends Animal {
    public Dog(String name) {
        super(name); // must call the parent constructor first
    }

    @Override
    public void makeSound() { // overriding: Dog has its own specific sound
        System.out.println(name + " barks: Woof!");
    }

    public void fetch() { // Dog-specific behavior, Animal knows nothing about this
        System.out.println(name + " fetches the ball");
    }
}
```

**python**

```python
class Animal:
    def __init__(self, name):
        self.name = name

    def eat(self):
        print(f"{self.name} is eating")

    def make_sound(self):
        print(f"{self.name} makes a generic animal sound")


# Dog IS-A Animal: it inherits everything Animal has, and can add or override
class Dog(Animal):
    def __init__(self, name):
        super().__init__(name)  # must call the parent constructor first

    def make_sound(self):  # overriding: Dog has its own specific sound
        print(f"{self.name} barks: Woof!")

    def fetch(self):  # Dog-specific behavior, Animal knows nothing about this
        print(f"{self.name} fetches the ball")


if __name__ == "__main__":
    dog = Dog("Rex")

    dog.eat()         # inherited directly from Animal, no need to rewrite it
    dog.make_sound()  # Dog's own overridden version runs, not Animal's
    dog.fetch()       # Dog-only behavior
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Animal {
protected:
    string name; // protected: visible to Animal and any subclass

public:
    Animal(string name) : name(name) {}

    void eat() {
        cout << name << " is eating" << endl;
    }

    virtual void makeSound() { // virtual so Dog is allowed to override it
        cout << name << " makes a generic animal sound" << endl;
    }
};

// Dog IS-A Animal: it inherits everything Animal has, and can add or override
class Dog : public Animal {
public:
    Dog(string name) : Animal(name) {} // must call the parent constructor first

    void makeSound() override { // overriding: Dog has its own specific sound
        cout << name << " barks: Woof!" << endl;
    }

    void fetch() { // Dog-specific behavior, Animal knows nothing about this
        cout << name << " fetches the ball" << endl;
    }
};

int main() {
    Dog dog("Rex");

    dog.eat();       // inherited directly from Animal, no need to rewrite it
    dog.makeSound(); // Dog's own overridden version runs, not Animal's
    dog.fetch();     // Dog-only behavior

    return 0;
}
```

**csharp**

```csharp
using System;

class Animal
{
    protected string name;

    public Animal(string name)
    {
        this.name = name;
    }

    public void Eat()
    {
        Console.WriteLine(name + " is eating");
    }

    public virtual void MakeSound()
    {
        Console.WriteLine(name + " makes a generic animal sound");
    }
}

class Dog : Animal
{
    public Dog(string name) : base(name)
    {
    }

    public override void MakeSound()
    {
        Console.WriteLine(name + " barks: Woof!");
    }

    public void Fetch()
    {
        Console.WriteLine(name + " fetches the ball");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Dog dog = new Dog("Rex");

        dog.Eat();
        dog.MakeSound();
        dog.Fetch();
    }
}
```

**go**

```go
package main

import "fmt"

type Animal struct {
	name string
}

func NewAnimal(name string) Animal {
	return Animal{name: name}
}

func (a *Animal) Eat() {
	fmt.Println(a.name + " is eating")
}

func (a *Animal) MakeSound() {
	fmt.Println(a.name + " makes a generic animal sound")
}

type Dog struct {
	Animal
}

func NewDog(name string) *Dog {
	return &Dog{Animal: NewAnimal(name)}
}

func (d *Dog) MakeSound() {
	fmt.Println(d.name + " barks: Woof!")
}

func (d *Dog) Fetch() {
	fmt.Println(d.name + " fetches the ball")
}

func main() {
	dog := NewDog("Rex")

	dog.Eat()
	dog.MakeSound()
	dog.Fetch()
}

```

---

## 7. Code Breakdown

- **class Dog extends Animal** declares that Dog inherits every field and method Animal defines.
- **super(name);** inside Dog’s constructor runs Animal’s constructor first, so the inherited name field gets initialized properly.
- **eat()** is never redefined in Dog, calling dog.eat() runs Animal’s exact implementation, inherited as-is.
- **makeSound()** is redefined in Dog, this is **overriding**, calling dog.makeSound() runs Dog’s version, not Animal’s.
- **fetch()** exists only on Dog, Animal has no concept of it, and a plain Animal reference could never call it.

---

## 8. Dry Run & Method Resolution

![Three calls on a Dog object: one inherited, one overridden, one Dog-only](../images/inheritance/1784884638456-437795473.png)

Here is exactly which class’s code actually runs for each call:

| Step | Call | What runs |
|---|---|---|
| 1 | dog.eat() | Animal’s eat(), inherited unchanged, prints "Rex is eating" |
| 2 | dog.makeSound() | Dog’s own override, prints "Rex barks: Woof!", NOT Animal’s generic version |
| 3 | dog.fetch() | Dog’s own method, Animal has no equivalent at all |

---

## 9. Behind the Scenes (Method Resolution)

![The runtime checking the subclass first for an override before falling back to the superclass](../images/inheritance/1784884640435-598272120.png)

When dog.makeSound() is called, the JVM does not simply run Animal’s version because the reference happens to be declared as Animal somewhere. It checks the object’s **actual** class (Dog) first for a matching method. Since Dog overrides makeSound(), that version runs. Only if a subclass does NOT override a method does the JVM fall back to the superclass’s version, exactly what happens with eat() above.

---

## 10. Real-World Use Cases & Industry Examples

![Inheritance modeling IS-A relationships across e-commerce, banking, social and gaming domains](../images/inheritance/1784884642488-664398582.png)

- **E-commerce:** PhysicalProduct and DigitalProduct both extend a shared Product base, sharing fields like price and name.
- **Banking:** SavingsAccount and CurrentAccount both extend BankAccount, sharing deposit()/withdraw() logic.
- **Social Media:** ImagePost and VideoPost both extend a shared Post base, sharing likes and comments handling.
- **Gaming:** Warrior and Mage both extend a shared Character base, sharing health and movement, while each adds its own special ability.

Some of the most widely used class hierarchies in Java itself follow this exact same pattern:

![Java’s exception hierarchy: Throwable at the root, branching into Exception and its own subclasses](../images/inheritance/1784884644573-797453641.png)

Java’s own exception system is a real inheritance hierarchy: **Throwable** is the root, **Exception** extends it, and specific exceptions like IOException and RuntimeException extend Exception further, each layer adding more specific meaning while inheriting the general "this is a throwable problem" behavior.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Shared logic is written once in the superclass and reused by every subclass. | Deep inheritance chains (five or six levels) become hard to trace and reason about. |
| Subclasses can be used anywhere the superclass is expected, thanks to the IS-A relationship. | Changing the superclass can unintentionally break every subclass that depends on it. |
| Overriding lets a subclass customize just the behavior that genuinely needs to differ. | Java allows only single inheritance of classes, forcing some designs toward interfaces instead. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Using inheritance for convenience even when the relationship is not truly IS-A, e.g. making Stack extend Vector just to reuse its methods.
- Forgetting to call super(...) explicitly when the superclass constructor needs arguments, causing a compile error.
- Overriding a method but forgetting the @Override annotation, silently creating a brand new method instead of actually overriding, if the signature does not match exactly.
- Building deep hierarchies "just in case," when a shallow hierarchy or composition would model the problem more clearly.

### 12.2 Best Practices

- Only use inheritance when the IS-A relationship is genuinely true, "a Dog IS-A Animal" holds up, "a Stack IS-A Vector" does not really.
- Always add @Override on intentionally overridden methods, so the compiler catches signature mistakes immediately.
- Keep shared logic in the superclass minimal and stable, so changes to it are less likely to ripple unexpectedly into subclasses.
- Prefer composition over inheritance when you just need to reuse behavior without a true IS-A relationship.

---

## 13. Key Takeaways & Cheat Sheet

- Inheritance lets a subclass acquire a superclass’s fields and methods, modeling a genuine IS-A relationship.
- A subclass can use inherited methods unchanged, override them with its own version, or add entirely new methods.
- super(...) calls the superclass constructor, and must run before the rest of the subclass constructor’s own logic.
- Method resolution always checks the object’s actual class first, falling back to the superclass only if no override exists.
- Inheritance is powerful but easy to overuse, reach for it only when IS-A genuinely holds, not just for code reuse.

| Term | One-line meaning |
|---|---|
| Superclass | The general class being extended |
| Subclass | The specific class that extends a superclass |
| extends | Keyword declaring an inheritance relationship |
| super(...) | Calls the superclass constructor or method |
| Overriding | Subclass providing its own version of an inherited method |

> **Interview tip**
> 
> If asked "when should you NOT use inheritance," the fastest correct answer is: when the relationship is not a genuine IS-A, or when you only want to reuse some behavior without wanting the subclass to be substitutable everywhere the superclass is expected, in that case, composition is usually the better tool.
