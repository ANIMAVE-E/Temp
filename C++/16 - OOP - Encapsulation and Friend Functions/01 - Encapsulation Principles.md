# Encapsulation Principles

*C++ › OOP - Encapsulation and Friend Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-16-oop-encapsulation-and-friend-functions/cpp-encapsulation-principles

Every class built across Modules 13 through 15 already leaned on one idea without naming it directly: keep member data private and only let outside code touch it through a controlled public interface. **Encapsulation** is the formal name for that idea and this topic pulls together why it matters and what it actually buys a real program.

---

## 1. What Encapsulation Actually Means

Encapsulation bundles data together with the functions that operate on it inside one class exactly like the first topic of Module 13 already described. The part this topic adds is the second half: hiding that data behind private and exposing only a deliberate public interface so outside code can never reach the raw internal state directly.

![Outside code reaching a class only through its public interface functions while the private data stays fully blocked from direct access](images/cpp-encapsulation-principles/1788862600995-755379327.png)

*Encapsulation forces every interaction with an object's data to pass through the class's own controlled interface.*

---

## 2. Benefit One: Enforcing Valid State

A class that only lets its data change through its own functions can check every change before allowing it. A Temperature class storing celsius as private can refuse to let it drop below absolute zero inside setCelsius() something a plain public double could never enforce on its own.

```cpp
class Temperature {
public:
    void setCelsius(double value) {
        if (value < -273.15) return; // enforces a physical rule, impossible with public data
        celsius = value;
    }
    double getCelsius() const { return celsius; }

private:
    double celsius = 0;
};
```

---

## 3. Benefit Two: Freedom to Change the Implementation

As long as a class's public interface stays the same its private internal representation can change completely without breaking any code that uses it. A Temperature class could switch from storing celsius to storing kelvin internally and every piece of outside code calling getCelsius() would keep working exactly the same way since it never depended on the internal representation in the first place.

![A Temperature class evolving from storing celsius internally to storing kelvin internally while keeping the exact same public interface](images/cpp-encapsulation-principles/1788862601917-259816082.png)

*A stable public interface lets a class's internal storage change completely without breaking any code that already uses it.*

```cpp
class Temperature {
public:
    double getCelsius() const { return kelvin - 273.15; } // same interface
    void setCelsius(double value) { kelvin = value + 273.15; } // different storage now

private:
    double kelvin = 273.15; // internal representation changed, interface did not
};
```

> **This is exactly why the private data itself is called an implementation detail**
>
> Outside code is only ever supposed to depend on a class's public interface never on how it stores its data internally. That separation is what lets the internal representation evolve freely later without becoming a breaking change for every piece of code already using the class.

---

## 4. Benefit Three: A Smaller Surface Area to Reason About

A class with ten private members and two public functions only asks a reader of outside code to understand those two functions. A class exposing all ten members publicly forces every caller to understand all ten and to trust every caller to use them correctly which multiplies the number of places a bug could hide across an entire codebase.

---

## 5. Encapsulation Is Not the Same as Just Using private

Marking every member private but then providing a getter and a setter for literally every single one without any validation logic at all barely earns any of encapsulation's real benefits. Real encapsulation comes from the public interface being a deliberate abstraction that hides meaningful implementation choices rather than from private being sprinkled on out of habit alone.

> **A trivial getter and setter pair is a common but weak form of encapsulation**
>
> A class where every private member has an unrestricted getX and setX pair that just reads or writes the raw value is barely more protected than making that member public in the first place. The real value shows up once a setter actually validates input or a getter actually computes something exactly like the examples throughout this topic.

---

## 6. A Second Worked Example: A Percentage Class

A Percentage class shows encapsulation enforcing a genuinely meaningful constraint. Its private value is always clamped between 0 and 100 no matter what a caller tries to set it to which would be impossible to guarantee if value were simply a public double.

```cpp
#include <iostream>
class Percentage {
public:
    void setValue(double v) {
        if (v < 0) value = 0;
        else if (v > 100) value = 100;
        else value = v;
    }
    double getValue() const { return value; }

private:
    double value = 0;
};

int main() {
    Percentage p;
    p.setValue(150); // clamped
    std::cout << p.getValue() << std::endl; // 100
    return 0;
}
```

---

## 7. A Third Worked Example: A Username With Format Rules

A UserAccount class enforcing a minimum username length shows encapsulation protecting a business rule rather than just a numeric range. Every caller creating an account is forced through the same validation no matter where in a program that account gets created.

```cpp
class UserAccount {
public:
    bool setUsername(std::string name) {
        if (name.length() < 3) return false; // rejects an invalid username
        username = name;
        return true;
    }
    std::string getUsername() const { return username; }

private:
    std::string username;
};
```

---

## 8. How This Connects to Everything Else in the Course

Encapsulation is the reason Module 13's constructors initialize objects into a valid state from the very first moment they exist. It is the reason the Access Specifiers topic introduced private as the default for a class. It is the foundation the Getters and Setters topic right after this one builds on directly.

---

## 9. Common Mistakes with Encapsulation

- Making every member public out of convenience which throws away nearly all of encapsulation's benefit.
- Adding a getter and setter for every private member without any real validation logic which barely earns more protection than public data would.
- Letting outside code depend on how a class stores its data internally rather than only on its public interface.
- Assuming private alone is what encapsulation means when the deliberate design of the public interface matters just as much.

---

## 10. A Fourth Worked Example: An Inventory Count That Cannot Go Negative

An InventoryItem class shows encapsulation preventing a genuinely common real bug. removeStock refuses to take the count below zero which a plain public integer decremented directly from many different places in a larger program could easily violate by accident.

```cpp
class InventoryItem {
public:
    bool removeStock(int amount) {
        if (amount > quantity) return false; // refuses to go negative
        quantity -= amount;
        return true;
    }
    int getQuantity() const { return quantity; }

private:
    int quantity = 0;
};
```

---

## 11. Encapsulation and Testing

> **A practical benefit worth knowing**
>
> A well encapsulated class is genuinely easier to test since every rule it enforces lives in exactly one place, its own functions, rather than being scattered across every piece of code that happens to touch its data. Testing InventoryItem's removeStock function once covers every caller in the program automatically.

---

## 12. Where Encapsulation Shows Up Again Later in This Course

The Friend Functions and Friend Classes topics right after this one describe C++'s deliberate narrow escape hatch around encapsulation. Module 21's exception handling later gives a setter a stronger tool than silently failing when it rejects an invalid value.

---

## 13. A Fifth Worked Example: A Traffic Light With Legal Transitions Only

A TrafficLight class shows encapsulation enforcing an ordering rule rather than just a numeric range. Its private currentState only changes through advance which always moves red to green to yellow and back to red never letting outside code jump straight from red to yellow.

```cpp
class TrafficLight {
public:
    void advance() {
        if (currentState == "red") currentState = "green";
        else if (currentState == "green") currentState = "yellow";
        else currentState = "red";
    }
    std::string getState() const { return currentState; }

private:
    std::string currentState = "red";
};
```

---

## 14. A Sixth Worked Example: A Sealed Configuration Object

An AppConfig class shows encapsulation used purely to lock values in place after startup. Every setting is set once through the constructor and no setter exists at all making the object effectively immutable once created despite still being a perfectly ordinary class.

```cpp
class AppConfig {
public:
    AppConfig(std::string envName, int portNumber) : environment(envName), port(portNumber) {}
    std::string getEnvironment() const { return environment; }
    int getPort() const { return port; }

private:
    std::string environment;
    int port;
};
```

---

## 15. Common Mistakes Revisited With Concrete Fixes

- Making TrafficLight's currentState public and letting some far away piece of code set it directly to an invalid sequence, the fix is always routing every change through advance.
- Giving AppConfig a setter it never needed just out of habit, the fix is asking first whether a value should ever legitimately change after construction.

---

## 16. One Sentence Summary Worth Memorizing

Encapsulation succeeds when a class's public interface expresses what callers are allowed to do while its private data quietly enforces what state is actually valid.

---

## 17. Encapsulation Across the Object Oriented Modules

Module 13 built the vocabulary of classes and objects. Module 14 taught them to specialize each other through inheritance. Module 15 taught them to behave differently at runtime through polymorphism. This topic ties all three back to the original reason any of it is worth doing at all, protecting an object's own data from misuse.

---

## 18. A Quick Self Check

A useful habit when reviewing any class is asking whether a caller could ever put an object into a state that should be impossible by calling its public functions in some unexpected order or with some unexpected value. If the answer is yes the encapsulation around that class still has a gap worth closing.

That single question catches more real bugs than almost any other review habit for object oriented code.

---

## 19. Key Takeaways

- **Encapsulation** bundles data with the functions that operate on it and hides that data behind a controlled public interface.
- Keeping data private lets a class enforce rules and reject invalid changes something plain public data cannot do.
- A stable public interface lets a class's private internal representation change freely without breaking code that already uses it.
- A smaller deliberate public interface gives outside code less to reason about and fewer places for a bug to hide.
- A trivial getter and setter pair with no real logic barely earns encapsulation's real benefits.
- Outside code should only ever depend on a class's public interface never on its private implementation details.
