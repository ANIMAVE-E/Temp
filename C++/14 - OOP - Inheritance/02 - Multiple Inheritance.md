# Multiple Inheritance

*C++ › OOP - Inheritance*

Source: https://algorithmxlr8.io/languages/cpp/module-14-oop-inheritance/cpp-multiple-inheritance

Single inheritance gave a derived class exactly one base class. C++ also allows a class to inherit from more than one base class at the same time which is called **multiple inheritance**. A HybridCar genuinely combines traits from an Engine and a Battery at once and multiple inheritance is the tool that lets one class model that directly.

---

## 1. Inheriting From More Than One Base

Multiple inheritance is written by listing each base class after the colon separated by a comma each with its own access level keyword. The derived class ends up with every public and protected member from every base class listed.

![An Engine class and a Battery class both feeding into a single HybridCar class through multiple inheritance](images/cpp-multiple-inheritance/1788861127938-834848023.png)

*Multiple inheritance lets one derived class combine members from more than one base class at once.*

```cpp
class Engine {
public:
    int horsepower = 0;
    void startEngine() { std::cout << "Engine started" << std::endl; }
};

class Battery {
public:
    int capacityKwh = 0;
    void chargeBattery() { std::cout << "Battery charging" << std::endl; }
};

class HybridCar : public Engine, public Battery { // inherits from both
public:
    void drive() {
        startEngine();   // from Engine
        chargeBattery(); // from Battery
    }
};
```

---

## 2. Each Base Contributes Its Own Memory

A HybridCar object physically contains a full Engine sized part and a full Battery sized part both at once alongside anything HybridCar adds itself. sizeof(HybridCar) reflects the combined size of both bases plus its own members which is a direct extension of how single inheritance already laid out memory in the previous topic.

```cpp
#include <iostream>
class Engine {
public:
    int horsepower = 0;
    void startEngine() { std::cout << "Engine started" << std::endl; }
};

class Battery {
public:
    int capacityKwh = 0;
    void chargeBattery() { std::cout << "Battery charging" << std::endl; }
};

class HybridCar : public Engine, public Battery {
public:
    void drive() {
        startEngine();
        chargeBattery();
    }
};

int main() {
    std::cout << sizeof(Engine) << std::endl;
    std::cout << sizeof(Battery) << std::endl;
    std::cout << sizeof(HybridCar) << std::endl; // roughly the sum of both plus its own members
    return 0;
}
```

---

## 3. The Ambiguity Problem

If two base classes happen to declare a member with the exact same name the derived class ends up with two equally valid candidates and a plain unqualified reference to that name becomes ambiguous and fails to compile. The fix is to qualify which base's version is meant using the scope resolution operator introduced back in Module 1's namespaces topic.

```cpp
class Engine {
public:
    void start() { std::cout << "Engine starting" << std::endl; }
};

class Battery {
public:
    void start() { std::cout << "Battery starting" << std::endl; } // same name as Engine's
};

class HybridCar : public Engine, public Battery {
public:
    void powerOn() {
        // start(); // ambiguous, the compiler cannot tell which start() is meant
        Engine::start();  // qualified, no longer ambiguous
        Battery::start(); // qualified
    }
};
```

---

## 4. The Diamond Problem

A trickier version of this ambiguity shows up when two base classes both inherit from the same shared base themselves forming a diamond shape in the inheritance chart. If both Engine and Battery inherited from a common Vehicle base HybridCar would end up with two separate copies of Vehicle's members one through each path which is rarely what anyone actually wants.

![A Vehicle class at the top feeding into both Engine and Battery which both then feed into HybridCar forming a diamond shape](images/cpp-multiple-inheritance/1788861128754-373099839.png)

*The diamond problem happens when two base classes share a common ancestor that ends up duplicated in the derived class.*

---

## 5. Virtual Inheritance as the Fix

C++ solves the diamond problem with **virtual inheritance**. Marking the inheritance from the shared ancestor as virtual in both middle classes tells C++ to keep only one shared copy of that ancestor's members rather than duplicating it once per path. This is an advanced technique that sits outside what this module needs in depth but recognizing the term and the problem it solves is worth having in mind.

```cpp
class Vehicle { public: std::string id; };

class Engine : public virtual Vehicle {}; // virtual inheritance
class Battery : public virtual Vehicle {}; // virtual inheritance

class HybridCar : public Engine, public Battery {}; // only one shared Vehicle part now
```

> **Not something every class needs**
>
> Most everyday multiple inheritance never runs into the diamond problem at all since it usually only shows up when two base classes happen to share a common ancestor. Reaching for virtual inheritance preemptively for every multiple inheritance case adds complexity that is rarely needed.

---

## 6. A Second Worked Example: A Flying Car

A FlyingCar combining a Drivable base and a Flyable base shows multiple inheritance modeling genuinely separate capabilities that a single class legitimately needs both of at once without either one being a more specific version of the other.

```cpp
#include <iostream>
class Drivable {
public:
    void drive() { std::cout << "Driving on the road" << std::endl; }
};

class Flyable {
public:
    void fly() { std::cout << "Flying through the air" << std::endl; }
};

class FlyingCar : public Drivable, public Flyable {};

int main() {
    FlyingCar car;
    car.drive(); // from Drivable
    car.fly();   // from Flyable
    return 0;
}
```

---

## 7. A Third Worked Example: A Class Combining Data From Two Sources

A ReportCard class combining an AttendanceRecord base and a GradeRecord base shows multiple inheritance used purely to merge two independent sets of data into one object rather than for shared behavior.

```cpp
#include <string>
class AttendanceRecord {
public:
    int daysPresent = 0;
};

class GradeRecord {
public:
    double averageScore = 0;
};

class ReportCard : public AttendanceRecord, public GradeRecord {
public:
    std::string studentName;
};

int main() {
    ReportCard card;
    card.studentName = "Priya";
    card.daysPresent = 180;    // from AttendanceRecord
    card.averageScore = 88.5;  // from GradeRecord
    return 0;
}
```

---

## 8. When to Reach for Multiple Inheritance

Multiple inheritance genuinely earns its place when a class needs to combine two or more separate capabilities that do not naturally form a single is-a chain the way HybridCar Flyable and Drivable examples above show. Many real codebases still use it sparingly since the ambiguity and diamond problems covered in this topic are real complexity that a simpler design sometimes avoids entirely.

---

## 9. Common Mistakes with Multiple Inheritance

- Calling a member name that exists in more than one base class without qualifying it which produces an ambiguous call.
- Not recognizing a diamond shaped inheritance chart and ending up with an unwanted duplicated copy of a shared ancestor's members.
- Reaching for multiple inheritance where a single base class and a member variable of another type would have modeled the design more simply.
- Forgetting that each base class listed needs its own explicit access level keyword in the inheritance declaration.

---

## 10. Constructor Order With Multiple Base Classes

When a derived class inherits from more than one base at once its base classes construct in the order they were listed in the inheritance declaration not the order they might appear in the derived constructor's initializer list. Engine would finish constructing before Battery does for a HybridCar declared as class HybridCar colon public Engine public Battery exactly mirroring the member declaration order rule Module 13's Constructors topic already covered for member variables.

```cpp
class HybridCar : public Engine, public Battery {
public:
    HybridCar() { std::cout << "HybridCar constructor" << std::endl; }
};
// construction order: Engine constructor, Battery constructor, then HybridCar constructor body
```

---

## 11. Destructor Order With Multiple Base Classes

Destruction reverses that same order exactly the way Module 13's Destructors topic covered for a single base class. HybridCar's own destructor runs first followed by Battery's destructor and finally Engine's destructor since Battery was listed after Engine in the inheritance declaration.

---

## 12. A Fourth Worked Example: Printable and Comparable Combined

A design combining two small focused base classes each contributing one narrow capability shows multiple inheritance used the way many real libraries actually use it. A Product class inheriting from both a Printable base and a Comparable base picks up a describe function and a compareTo function without either base needing to know the other exists.

```cpp
#include <iostream>
class Printable {
public:
    void print() { std::cout << "Printable object" << std::endl; }
};

class Comparable {
public:
    bool isGreaterThan(int value, int other) { return value > other; }
};

class Product : public Printable, public Comparable {
public:
    double price = 0;
};

int main() {
    Product item;
    item.price = 25.0;
    item.print(); // from Printable
    std::cout << item.isGreaterThan(30, 20) << std::endl; // from Comparable
    return 0;
}
```

---

## 13. Multiple Inheritance Compared to Single and Multilevel

| Pattern | How many direct bases per class | Shape |
|---|---|---|
| Single inheritance | One | A single link |
| Multiple inheritance | Two or more at the same level | One class combining several bases |
| Multilevel inheritance | One per level but chained | A straight chain across levels |

---

## 14. A Fifth Worked Example: Resolving a Genuine Name Clash Cleanly

A slightly larger version of the ambiguity example shows the qualified call style used naturally inside a real function rather than as an isolated snippet. It keeps a HybridCar's powerOn function readable even though two of its bases share a function name.

```cpp
#include <iostream>
class Engine {
public:
    void reset() { std::cout << "Engine reset" << std::endl; }
};

class Battery {
public:
    void reset() { std::cout << "Battery reset" << std::endl; }
};

class HybridCar : public Engine, public Battery {
public:
    void fullReset() {
        Engine::reset();
        Battery::reset();
        std::cout << "HybridCar fully reset" << std::endl;
    }
};

int main() {
    HybridCar car;
    car.fullReset();
    return 0;
}
```

---

## 15. Common Mistakes Revisited With a Concrete Fix

- Calling reset() directly on a HybridCar without qualifying it fails to compile since both Engine and Battery offer one. The fix is always Engine::reset() or Battery::reset() explicitly.
- Assuming the compiler will silently pick one base's version for you the way some other languages might. C++ never guesses here and always requires the qualification.

---

## 16. Multiple Inheritance in Real Codebases

> **Used carefully more often than used heavily**
>
> Multiple inheritance shows up in real production C++ but usually in a restrained form similar to the Printable and Comparable example earlier in this topic. Small focused base classes each contributing one narrow capability tend to work out far better than large bases with overlapping responsibilities that would make ambiguity and the diamond problem far more likely to show up.

---

## 17. A Sixth Worked Example: Three Bases at Once

Nothing limits multiple inheritance to exactly two bases. A SmartWatch could inherit from Timekeeper HeartRateMonitor and NotificationReceiver all at once picking up one focused capability from each without any of the three needing to know the other two even exist.

```cpp
#include <iostream>
class Timekeeper { public: void showTime() { std::cout << "12:00" << std::endl; } };
class HeartRateMonitor { public: void showHeartRate() { std::cout << "72 bpm" << std::endl; } };
class NotificationReceiver { public: void showNotification() { std::cout << "New message" << std::endl; } };

class SmartWatch : public Timekeeper, public HeartRateMonitor, public NotificationReceiver {};

int main() {
    SmartWatch watch;
    watch.showTime();
    watch.showHeartRate();
    watch.showNotification();
    return 0;
}
```

---

## 18. Multiple Inheritance Adds No Extra Runtime Cost by Itself

Inheriting from several bases at once does not by itself make member function calls any slower than single inheritance would. The extra cost some people associate with multiple inheritance almost always actually comes from virtual inheritance solving the diamond problem not from multiple inheritance on its own.

---

## 19. Key Takeaways

- **Multiple inheritance** lets a derived class inherit from more than one base class at the same time.
- It is written as class Derived colon public Base1 public Base2 listing every base class after the colon separated by a comma.
- A derived object physically contains a full sized part for every base class it inherits from.
- A member with the same name declared in two different base classes becomes ambiguous unless qualified with BaseName::member.
- The diamond shaped case where two bases share a common ancestor needs virtual inheritance to avoid a duplicated shared part.
- Multiple inheritance fits best when a class genuinely combines separate capabilities rather than forming a single is-a chain.
