# Getters and Setters

*C++ › OOP - Encapsulation and Friend Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-16-oop-encapsulation-and-friend-functions/cpp-getters-and-setters

The previous topic showed getCelsius() and setCelsius() without naming the pattern directly. A function that reads a private member's value is called a **getter** or accessor. A function that changes a private member's value is called a **setter** or mutator. Together they are the single most common way encapsulation actually gets implemented in everyday C++ code.

---

## 1. The Standard Naming Pattern

A getter for a member named balance is conventionally named getBalance() and a setter is conventionally named setBalance(). This naming convention is not enforced by the compiler in any way but it is followed consistently enough across real C++ codebases that breaking from it without a strong reason tends to confuse readers.

```cpp
class BankAccount {
public:
    double getBalance() const { return balance; }       // getter
    void setBalance(double value) {                     // setter
        if (value >= 0) balance = value;
    }

private:
    double balance = 0;
};
```

---

## 2. A Getter Marked const

A getter should almost always be marked const since reading a value should never modify the object it belongs to. Marking it const also lets the getter be called on a const object or through a const reference which a non const function cannot be. That becomes relevant once function parameters start taking objects by const reference regularly.

```cpp
void printBalance(const BankAccount& account) {
    std::cout << account.getBalance() << std::endl; // only works because getBalance is const
}
```

---

## 3. A Setter Enforcing a Rule

The whole reason to prefer a setter over a plain public member is the chance to validate a new value before accepting it exactly as the encapsulation topic already demonstrated. setBalance() above silently ignores a negative value. A stricter version could instead signal an error more loudly rather than silently doing nothing.

```cpp
class BankAccount {
public:
    bool setBalance(double value) { // returns whether it succeeded
        if (value < 0) return false;
        balance = value;
        return true;
    }
    double balance = 0;
};
```

---

## 4. A Read Only Property

Not every member needs both a getter and a setter. A member that should never change after an object is constructed such as an account's id can expose only a getter and no setter at all making it effectively read only from outside the class while it can still be set once inside the constructor.

```cpp
class BankAccount {
public:
    BankAccount(int accountId) : id(accountId) {}
    int getId() const { return id; } // no setId(), id cannot change after construction

private:
    int id;
};
```

---

## 5. A Write Only Style Member

The opposite pattern is rarer but does show up: a setter with no matching getter for something like a password that should be settable but should never be read back out in plain form. A real PasswordProtected class would typically only expose a verifyPassword function comparing an attempt rather than exposing the stored value in any readable form at all.

```cpp
class SecureAccount {
public:
    void setPassword(std::string p) { password = p; } // no getPassword() at all
    bool verifyPassword(std::string attempt) { return attempt == password; }

private:
    std::string password;
};
```

---

## 6. A Computed Getter

A getter is not required to simply return a stored member as is. It can compute and return a derived value on demand instead. A Rectangle class could store only width and height while offering a getArea() getter that computes width times height fresh every time it is called rather than storing a separate area member that would need to stay manually synced.

```cpp
class Rectangle {
public:
    double getArea() const { return width * height; } // computed not stored

    double width;
    double height;
};
```

> **Fewer stored members means fewer things that can drift out of sync**
>
> Storing width height and a separate area member all at once creates a real risk: changing width without remembering to update area leaves the object in an inconsistent state. Computing area on demand inside a getter removes that risk entirely since there is nothing stored that could ever go stale.

---

## 7. A Setter That Triggers a Side Effect

A setter is also free to do more than just store a value. A Thermostat class's setTargetTemperature could both store the new target and immediately trigger a heater or cooler function letting a single method call keep an object's internal state and its real world effect perfectly synchronized.

```cpp
class Thermostat {
public:
    void setTargetTemperature(double temp) {
        targetTemp = temp;
        if (temp > currentTemp) turnOnHeater();
        else turnOnCooler();
    }

private:
    double targetTemp = 20, currentTemp = 20;
    void turnOnHeater() { std::cout << "Heater on" << std::endl; }
    void turnOnCooler() { std::cout << "Cooler on" << std::endl; }
};
```

---

## 8. A Second Worked Example: A Progress Tracker

A ProgressTracker class combines a validated setter with a computed getter at once. setCompletedTasks clamps its input while getPercentComplete derives a percentage from two stored counts on demand rather than storing the percentage separately.

```cpp
class ProgressTracker {
public:
    void setCompletedTasks(int count) {
        completed = count < 0 ? 0 : count;
    }
    double getPercentComplete() const {
        return totalTasks == 0 ? 0 : (100.0 * completed / totalTasks);
    }

    int totalTasks = 10;
    int completed = 0;
};
```

---

## 9. Common Mistakes with Getters and Setters

- Forgetting const on a getter and then being unable to call it on a const object or through a const reference parameter.
- Writing a setter that silently ignores invalid input without any way for the caller to know the assignment failed.
- Storing a computed value as its own member instead of deriving it fresh inside a getter which risks it drifting out of sync.
- Adding a getter and setter for every single member automatically without asking whether that member should really be exposed at all.

---

## 10. A Third Worked Example: A Temperature Range With Two Related Setters

A ThermostatRange class shows two setters that must stay consistent with each other. setMinTemp and setMaxTemp both check against the other value before accepting a change which a pair of unrestricted public members could never guarantee on their own.

```cpp
class ThermostatRange {
public:
    bool setMinTemp(double v) {
        if (v > maxTemp) return false;
        minTemp = v;
        return true;
    }
    bool setMaxTemp(double v) {
        if (v < minTemp) return false;
        maxTemp = v;
        return true;
    }

private:
    double minTemp = 15, maxTemp = 25;
};
```

---

## 11. Getters and Setters Compared to Public Data One More Time

| Capability | Public member | Getter and setter pair |
|---|---|---|
| Validating a new value | No | Yes |
| Computing a value on demand | No | Yes |
| Changing internal storage without breaking callers | No | Yes |
| Triggering a side effect on change | No | Yes |

---

## 12. This Topic Closes the Loop Started by Encapsulation Principles

Everything the previous topic argued for in the abstract now gets its concrete everyday form right here. Controlled access validated changes and a stable interface over a changeable implementation all live inside the getter and setter pattern.

---

## 13. A Fourth Worked Example: A Lazily Computed Getter

A ReportGenerator class shows a getter that computes an expensive result only the first time it is asked for then caches it for every call after that. Callers still just see a plain getSummary function with no idea the expensive work only happened once behind the scenes.

```cpp
class ReportGenerator {
public:
    std::string getSummary() {
        if (!cached) {
            summary = buildExpensiveSummary();
            cached = true;
        }
        return summary;
    }

private:
    bool cached = false;
    std::string summary;
    std::string buildExpensiveSummary() { return "Full report"; }
};
```

---

## 14. A Fifth Worked Example: A Setter Returning the Previous Value

A setter is free to return something more useful than nothing at all. This version of setVolume returns the previous volume letting a caller easily restore it later without needing a separate getter call beforehand.

```cpp
class Speaker {
public:
    int setVolume(int newVolume) {
        int old = volume;
        volume = newVolume;
        return old; // returns what it used to be
    }

private:
    int volume = 50;
};
```

---

## 15. One Sentence Summary Worth Memorizing

A getter or setter earns its place the moment it does something a plain public member never could such as validating computing caching or reporting what changed.

---

## 16. Getters Setters and the Rest of This Course

The Friend Functions topic right after this one covers the deliberate exception to needing a getter at all. Module 19's standard library containers expose their own size and access functions following this exact same pattern at a much larger scale.

---

## 17. A Quick Self Check

Before adding a getter or setter to a new class it helps to ask what specifically it protects or computes beyond the plain stored value. An answer that is genuinely nothing is a sign a plain public member might actually be the more honest choice for that particular piece of data.

That honest answer usually points straight to the right design decision faster than any general rule could.

> **A closing reminder**
>
> Every example in this topic either protected a value or computed one or reacted to a change and that is exactly the bar worth holding every future getter and setter to.

Revisiting older classes with that same question in mind is often where the most valuable small refactors in a codebase quietly come from.

---

## 18. Key Takeaways

- A **getter** reads a private member's value and a **setter** changes it. Together they are the standard way to expose controlled access to private data.
- Getters are conventionally named getX() setters setX() and a getter should almost always be marked const.
- A setter's real value comes from validating a new value before accepting it something a plain public member cannot do.
- A member that should never change after construction can expose a getter with no setter at all. The reverse pattern exists too for write only data like a password.
- A getter can compute and return a derived value on demand instead of simply returning a stored member.
- A setter can also trigger a meaningful side effect beyond just storing the new value.
