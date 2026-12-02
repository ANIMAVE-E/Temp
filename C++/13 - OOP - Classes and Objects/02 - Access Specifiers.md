# Access Specifiers

*C++ › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/cpp/module-13-oop-classes-and-objects/cpp-access-specifiers

C++ controls who can reach a class's member through three access specifier keywords. public private and protected each draw a different line around what outside code is allowed to touch. The previous topic already showed private being the default for a class. This topic covers all three keywords properly and shows exactly what each one permits both from outside code and from a couple of other angles worth knowing well.

---

## 1. public Members in Depth

A **public** member can be reached from anywhere the object itself is visible. Any function outside the class including main() can read or call a public member directly through the dot operator. Public is the section of a class that forms its actual usable interface. Everything a class wants outside code to be able to do belongs here.

```cpp
#include <string>
class Car {
public:
    std::string brand; // reachable from anywhere
    void accelerate() { speed += 10; } // reachable from anywhere

private:
    int speed;
};

int main() {
    Car car1;
    car1.brand = "Toyota"; // fine
    car1.accelerate();     // fine
    return 0;
}
```

A class's public section is effectively a promise to every piece of code that ever uses it. As long as that public section stays the same the class is free to change everything behind it exactly like the upcoming Encapsulation Principles topic in Module 16 explains in full.

---

## 2. private Members in Depth

A **private** member can only be reached from inside the class's own member functions. Code outside the class cannot touch a private member directly even through an object. Trying to write car1.speed from main() when speed is private simply fails to compile with an access error rather than doing anything unexpected at runtime.

```cpp
class Car {
public:
    void accelerate() {
        speed += 10; // fine, this is a member function of Car itself
    }

private:
    int speed; // only reachable from inside Car's own functions
};

int main() {
    Car car1;
    // car1.speed = 100; // compile error, speed is private
    car1.accelerate();   // fine, goes through a public function instead
    return 0;
}
```

---

## 3. protected Members Previewed

A **protected** member behaves exactly like a private member for outside code. It stays unreachable from outside the class. The real difference only shows up once inheritance enters the picture in Module 14. A derived class is allowed to reach a protected member of its base class even though outside code still cannot.

![A Vehicle base class with a protected fuelLevel that a derived SportsCar can reach directly while outside code stays blocked either way](images/cpp-access-specifiers/1788854567615-908003228.png)

*protected behaves like private for outside code but opens a door for a derived class once inheritance is involved.*

```cpp
class Vehicle {
protected:
    double fuelLevel = 100.0; // not private, not fully public either
};

class SportsCar : public Vehicle {
public:
    void refuel() {
        fuelLevel = 100.0; // fine, SportsCar can reach Vehicle's protected member
    }
};

int main() {
    SportsCar car1;
    // car1.fuelLevel = 50.0; // still a compile error, protected blocks outside code too
    return 0;
}
```

---

## 4. A Class Can Have Multiple Sections

A class is not limited to one section of each keyword. public private and protected can each appear more than once and in any order inside the same class body. Every member declared after one of these labels belongs to that access level until another label appears or the class body ends.

```cpp
class Robot {
public:
    void greet();       // public section starts

private:
    int batteryLevel;   // private section starts

public:
    void reportStatus(); // a second public section, perfectly legal
};
```

> **A common real style is grouping by purpose not by order**
>
> Repeating public and private sections lets a class group its members by purpose such as construction related functions in one section and internal helper functions in another rather than being forced to keep all public members before all private ones. Both styles compile identically. This is purely about what reads clearest to another programmer.

---

## 5. Why Keep Data Private

Marking member variables private and only exposing controlled access through public member functions is the core idea behind **encapsulation**. Module 16 covers encapsulation in full but the reasoning shows up naturally here already. Hiding the raw data stops outside code from setting it to an invalid value directly and lets the class validate every change through its own function.

![main function reaching a public deposit and getBalance function on a BankAccount but blocked from reaching the private balance directly](images/cpp-access-specifiers/1788854566784-982583262.png)

*Outside code can only reach a class through its public section. Private members stay reachable only from the class's own functions.*

```cpp
class BankAccount {
public:
    void deposit(double amount) {
        if (amount > 0) balance += amount; // the class enforces its own rule
    }
    double getBalance() { return balance; }

private:
    double balance = 0;
};

int main() {
    BankAccount account;
    account.deposit(100); // goes through the guarded public function
    // account.balance = -500; // impossible from here, balance is private
    return 0;
}
```

> **What if balance were public instead**
>
> Without private a line like account.balance = -500 would compile and run without any check at all. Keeping balance private forces every change to go through deposit() where the amount > 0 rule actually gets enforced. This single example is worth remembering since it is the exact reasoning behind almost every private member in real C++ code.

---

## 6. A Second Worked Example: An Employee Class

A second example makes the same point in a different domain. An Employee class might keep salary private while exposing a raiseSalary() function that refuses to accept a negative raise something a plain public salary member could never enforce.

```cpp
#include <iostream>
#include <string>
class Employee {
public:
    std::string name;

    void raiseSalary(double amount) {
        if (amount > 0) salary += amount; // rejects a negative or zero raise
    }
    double getSalary() { return salary; }

private:
    double salary = 0;
};

int main() {
    Employee emp;
    emp.name = "Riya";
    emp.raiseSalary(5000);  // accepted
    emp.raiseSalary(-2000); // silently rejected, salary cannot go down through this function
    std::cout << emp.getSalary() << std::endl; // 5000
    return 0;
}
```

---

## 7. A Third Worked Example: A Library Book

A LibraryBook class can keep its checked out status private while exposing checkOut() and returnBook() functions that refuse to check out a book that is already checked out. This prevents a bug where two different pieces of code both think they successfully checked out the same physical book at once.

```cpp
#include <iostream>
#include <string>
class LibraryBook {
public:
    std::string title;

    bool checkOut() {
        if (isCheckedOut) return false; // already taken, refuse
        isCheckedOut = true;
        return true;
    }
    void returnBook() { isCheckedOut = false; }

private:
    bool isCheckedOut = false;
};

int main() {
    LibraryBook book;
    book.title = "Clean Code";
    std::cout << book.checkOut() << std::endl; // 1, true, succeeded
    std::cout << book.checkOut() << std::endl; // 0, false, already checked out
    return 0;
}
```

---

## 8. Access Is Checked at Compile Time

An access violation such as reaching a private member from outside its class is caught entirely at compile time. It never becomes a runtime crash or a silent bug in a finished program. This is actually one of the more reassuring aspects of C++'s access control: if the code compiles at all the access rules were already fully respected before the program ever ran.

---

## 9. Common Mistakes with Access Specifiers

- Forgetting to add a public: section at all and being confused why every member is unreachable from outside the class.
- Assuming protected behaves like public when it actually still blocks outside code and only opens access for a derived class.
- Making every member public out of convenience which throws away the entire benefit encapsulation is meant to provide.
- Expecting an access violation to be caught at runtime when in reality it is always caught earlier at compile time.

---

## 10. A Member Function's Own Access Level Does Not Depend on Where It Is Defined

Declaring a member function inside the class as public and then defining its body separately outside the class with the scope resolution operator does not change that function's access level at all. It stays exactly as public private or protected as it was declared inside the class body no matter where the body itself physically lives.

```cpp
class Car {
public:
    void accelerate(); // declared public here

private:
    int speed = 0;
};

void Car::accelerate() { // defined outside, still public, nothing changed
    speed += 10;
}
```

---

## 11. What a Compiler Error for This Actually Looks Like

Recognizing this specific kind of error quickly saves real debugging time. Attempting to reach a private member from outside its class typically produces an error naming the member as inaccessible along with a note pointing back at the private: label that caused it. Learning to recognize that shape of error immediately as an access problem rather than something more mysterious is a genuinely useful skill.

```cpp
class Car {
private:
    int speed = 0;
};

int main() {
    Car car1;
    // car1.speed = 100; // will not compile
    // a real compiler reports something close to:
    // error: 'int Car::speed' is private within this context
    // note: declared private here
    return 0;
}
```

---

## 12. A Fourth Worked Example: A Secure Vault

A SecureVault class shows private data protecting something genuinely sensitive. The correct combination stays private and the only public operation is tryUnlock() which compares an attempt against it without ever exposing the real value to outside code at all.

```cpp
#include <iostream>
class SecureVault {
public:
    bool tryUnlock(int attempt) {
        return attempt == combination; // outside code never sees combination directly
    }

private:
    int combination = 4821;
};

int main() {
    SecureVault vault;
    std::cout << vault.tryUnlock(1234) << std::endl; // 0, false
    std::cout << vault.tryUnlock(4821) << std::endl; // 1, true
    // there is no way for outside code to ever read combination itself
    return 0;
}
```

---

## 13. Access Specifiers Add No Runtime Cost

> **A purely compile time concept**
>
> Access specifiers exist entirely for the compiler to check while compiling. They do not change how an object is laid out in memory and they add zero runtime overhead once the program is actually running. This is different from a feature like virtual functions covered later which does introduce a small runtime cost. Access checking is essentially free.

---

## 14. Choosing Between private and protected in Practice

A good default rule: reach for private first for every member unless a specific reason says otherwise. Only switch a member to protected once a class is genuinely designed to be inherited from and a derived class truly needs direct access to that specific member rather than going through a public function. Marking everything protected out of habit just in case defeats much of the benefit private was providing in the first place.

---

## 15. Private Member Functions Not Just Private Data

Everything covered so far marked data private but a member function can be private too. A private member function is only callable from inside the class's other member functions and works well for an internal helper step that outside code was never meant to call directly on its own.

```cpp
#include <iostream>
class Car {
public:
    void accelerate() {
        speed += 10;
        logSpeedChange(); // fine, called from inside the class
    }

private:
    void logSpeedChange() { // internal helper, not part of Car's real public interface
        std::cout << "Speed changed to " << speed << std::endl;
    }
    int speed = 0;
};

int main() {
    Car car1;
    car1.accelerate();
    // car1.logSpeedChange(); // error, private, unreachable from outside
    return 0;
}
```

---

## 16. Getters as the Standard Way to Expose Private Data

Keeping data private does not mean outside code can never read it at all. It means reading it has to go through a deliberate function the class controls usually called a getter. Module 16's Getters and Setters topic covers this pattern in full but the shape of it is already familiar from the BankAccount example earlier in this topic.

```cpp
class Car {
public:
    int getSpeed() const { return speed; } // controlled read access

private:
    int speed = 0;
};
```

---

## 17. Access Specifiers Apply Per Class Not Per Object

An access rule belongs to the class definition itself rather than to any individual object. Two Car objects never have different access rules from each other since both were built from the exact same class. A member being private always means private for every object of that class without exception.

---

## 18. Key Takeaways

- **public** members are reachable from anywhere the object is visible including outside code.
- **private** members are reachable only from inside the class's own member functions.
- **protected** members behave like private members for outside code but stay reachable from a derived class once inheritance is involved.
- A class can repeat public private and protected sections as many times as needed in any order.
- Keeping data private and exposing it only through public functions is the foundation of encapsulation covered fully in Module 16.
- An access violation is always caught at compile time never as a surprise at runtime.
