# Access Control in Inheritance

*C++ › OOP - Inheritance*

Source: https://algorithmxlr8.io/languages/cpp/module-14-oop-inheritance/cpp-access-control-in-inheritance

Every inheritance example so far in this module used class Derived : public Base. That public keyword right before the base class name is itself an access level and it is not the only option. C++ also allows protected and private inheritance and each one changes how the base class's members map into the derived class.

---

## 1. The Three Inheritance Access Levels

With **public inheritance** a base class's public members stay public in the derived class and its protected members stay protected. This is by far the most common choice and it is what every earlier topic in this module used because it preserves an honest is-a relationship.  
  
With **protected inheritance** a base class's public members become protected in the derived class. Outside code can no longer reach them through a derived object at all even though they were public in the base.  
  
With **private inheritance** a base class's public and protected members both become private in the derived class. Nothing further derived from this class can reach them either since they stop being visible past this one level.

| Inheritance keyword | Base's public becomes | Base's protected becomes |
|---|---|---|
| public | public | protected |
| protected | protected | protected |
| private | private | private |

---

## 2. Seeing the Difference in Code

```cpp
#include <iostream>
#include <string>
class Vehicle {
public:
    std::string brand;
};

class Car : public Vehicle { // public inheritance
    // brand stays public here
};

class RentalCar : private Vehicle { // private inheritance
public:
    void showBrand() { std::cout << brand << std::endl; } // fine, reachable from inside RentalCar
};

int main() {
    Car myCar;
    myCar.brand = "Toyota"; // fine, Car used public inheritance

    RentalCar myRental;
    // myRental.brand = "Honda"; // error, brand became private through RentalCar's private inheritance
    return 0;
}
```

---

## 3. Private Base Members Never Change

No matter which inheritance access level is used a base class's actual private members stay completely unreachable from the derived class exactly as covered in the Single Inheritance topic. The public protected and private inheritance keyword only ever affects how the base's own public and protected members map into the derived class not its private ones which were already off limits.

---

## 4. public Inheritance Preserves the is-a Relationship

public inheritance is what lets a Car be treated as a Vehicle anywhere a Vehicle is expected which becomes especially important once base class pointers and runtime polymorphism arrive in Module 15. This is the technical reason public inheritance stays the default choice: it keeps the substitutability that makes a derived class genuinely usable as a stand in for its base.

---

## 5. protected Inheritance in Practice

protected inheritance is rare in everyday C++ but it does have a real use: it lets a further derived class still reach the base's members while sealing outside code out of them entirely even through a Car object directly. A RaceCar deriving from Car with protected inheritance could still reach Vehicle's brand internally while main() could no longer reach car.brand at all through a Car object.

```cpp
#include <iostream>
#include <string>
class Vehicle {
public:
    std::string brand;
};

class Car : protected Vehicle { // protected inheritance
public:
    void showBrand() { std::cout << brand << std::endl; } // fine, still reachable inside Car
};

class RaceCar : public Car {
public:
    void printBrand() { std::cout << brand << std::endl; } // fine, brand is protected through Car
};

int main() {
    Car myCar;
    // myCar.brand = "Toyota"; // error, brand is protected now, not public
    return 0;
}
```

---

## 6. private Inheritance in Practice

private inheritance is reserved for a narrower case: reusing a base class's implementation internally without exposing an is-a relationship to outside code at all or even to a further derived class. RentalCar above can use Vehicle's brand inside its own functions but nothing outside RentalCar not even a class inheriting from RentalCar can reach it. This ends up closer to composition in spirit even though it is written with inheritance syntax.

> **private inheritance is sometimes called implemented in terms of**
>
> A common way to describe private inheritance in words is saying RentalCar is implemented in terms of Vehicle rather than saying a RentalCar is a Vehicle. That phrasing captures exactly why it behaves so differently from public inheritance despite looking similar in the class declaration.

---

## 7. When to Use Something Other Than public

public inheritance should be the default choice whenever the derived class genuinely is a kind of the base class which covers the overwhelming majority of real designs. private inheritance is reserved for a narrower case: reusing a base class's implementation internally without exposing an is-a relationship to outside code at all. It shows up rarely enough in everyday C++ that public inheritance is worth treating as the default unless a specific reason says otherwise.

---

## 8. A Second Worked Example: Comparing All Three on the Same Class

Seeing all three access levels applied to the exact same base class side by side makes the practical difference concrete. Three separate derived classes all inheriting from the same Vehicle base but each choosing a different inheritance access level end up with three different sets of rules for who can reach brand.

```cpp
#include <string>
class Vehicle { public: std::string brand; };

class PublicCar : public Vehicle {};       // brand stays public
class ProtectedCar : protected Vehicle {};  // brand becomes protected
class PrivateCar : private Vehicle {};      // brand becomes private

int main() {
    PublicCar a;
    a.brand = "Toyota"; // fine

    ProtectedCar b;
    // b.brand = "Honda"; // error

    PrivateCar c;
    // c.brand = "Ford"; // error
    return 0;
}
```

---

## 9. Common Mistakes with Access Control in Inheritance

- Forgetting to write public before a base class name and accidentally getting private inheritance instead since that is the default for a class if the keyword is left out entirely.
- Reaching for protected or private inheritance without a specific reason when public inheritance would have modeled the relationship more honestly.
- Assuming private inheritance blocks a base's private members differently than public inheritance does when in reality private members are always unreachable from a derived class regardless of the inheritance access level chosen.
- Expecting a class using private inheritance to still work as a stand in for its base through a base class pointer the way public inheritance allows.

---

## 10. Inheritance Access Level Is Independent From Member Access Level

It helps to keep two separate ideas from getting tangled together. A member's own access level such as public or private on brand inside Vehicle is one thing. The inheritance access level such as public or private written on Car's own inheritance declaration is a completely separate setting layered on top of it. The table earlier in this topic shows exactly how the two combine.

---

## 11. A Fourth Worked Example: A Deliberate private Inheritance Design

A Stack implemented privately on top of a std::vector like container shows private inheritance used the way real production code sometimes genuinely reaches for it. Stack reuses the underlying container's push and pop style operations internally but deliberately does not want to expose the full underlying container interface to its own callers.

```cpp
#include <iostream>
#include <vector>
class SimpleList {
public:
    void add(int value) { data.push_back(value); }
    int size() { return data.size(); }
protected:
    std::vector<int> data;
};

class Stack : private SimpleList { // reuses SimpleList internally, does not expose it
public:
    void push(int value) { add(value); }       // wraps the inherited function
    int count() { return size(); }              // wraps the inherited function
};

int main() {
    Stack s;
    s.push(10);
    std::cout << s.count() << std::endl; // 1
    // s.add(20); // error, add() became private through private inheritance
    return 0;
}
```

---

## 12. Access Control in Inheritance Compared Across the Three Keywords

| Inheritance keyword | Is-a relationship preserved for outside code | Typical real use |
|---|---|---|
| public | Yes | The default choice for almost every design |
| protected | No, but a further derived class can still reach base members | Rare, a narrow multilevel case |
| private | No | Reusing an implementation internally without exposing it |

---

## 13. Verifying Understanding With a Quick Self Check

A good way to confirm this topic has landed is predicting what each of the three lines in the earlier Comparing All Three example would do before running it. If PublicCar's line compiles and both ProtectedCar and PrivateCar's lines correctly fail that confirms a solid grasp of exactly how the three keywords each reshape brand's reachability.

---

## 14. Inheritance Access Level Is Independent From Member Access Level

It helps to keep two separate ideas from getting tangled together. A member's own access level such as public or private on brand inside Vehicle is one thing. The inheritance access level such as public or private written on Car's own inheritance declaration is a completely separate setting layered on top of it. The table earlier in this topic shows exactly how the two combine.

---

## 15. A Fourth Worked Example: A Deliberate private Inheritance Design

A Stack implemented privately on top of a simple list container shows private inheritance used the way real production code sometimes genuinely reaches for it. Stack reuses the underlying container's operations internally but deliberately does not want to expose the full underlying container interface to its own callers.

```cpp
#include <iostream>
#include <vector>
class SimpleList {
public:
    void add(int value) { data.push_back(value); }
    int size() { return data.size(); }
protected:
    std::vector<int> data;
};

class Stack : private SimpleList { // reuses SimpleList internally does not expose it
public:
    void push(int value) { add(value); }       // wraps the inherited function
    int count() { return size(); }              // wraps the inherited function
};

int main() {
    Stack s;
    s.push(10);
    std::cout << s.count() << std::endl; // 1
    // s.add(20); // error add() became private through private inheritance
    return 0;
}
```

---

## 16. Access Control in Inheritance Compared Across the Three Keywords

| Inheritance keyword | Is-a relationship preserved for outside code | Typical real use |
|---|---|---|
| public | Yes | The default choice for almost every design |
| protected | No but a further derived class can still reach base members | Rare a narrow multilevel case |
| private | No | Reusing an implementation internally without exposing it |

---

## 17. Verifying Understanding With a Quick Self Check

A good way to confirm this topic has landed is predicting what each line in the earlier Comparing All Three example would do before running it. PublicCar's line should compile fine while both ProtectedCar's and PrivateCar's lines should correctly fail confirming a solid grasp of exactly how the three keywords each reshape brand's reachability.

---

## 18. A Fifth Worked Example: Layered Access Across a Chain

Combining this topic with multilevel inheritance shows access levels compounding across several links. If Car inherits from Vehicle using protected inheritance and then SportsCar inherits from Car using public inheritance brand ends up protected in SportsCar too since protected demoted it once already and public inheritance at the next link cannot promote it back up.

```cpp
#include <iostream>
#include <string>
class Vehicle { public: std::string brand; };
class Car : protected Vehicle {};       // brand becomes protected here
class SportsCar : public Car {          // public inheritance cannot undo that demotion
public:
    void show() { std::cout << brand << std::endl; } // fine still protected reachable inside
};

int main() {
    SportsCar s;
    // s.brand = "Ferrari"; // still an error, brand stayed protected through the whole chain
    return 0;
}
```

---

## 19. Common Mistakes Revisited With a Layered Example

- Assuming a later public inheritance link in a chain can restore access that an earlier protected or private link already demoted.
- Forgetting that access level changes only ever demote never promote as members flow down through a chain of inheritance links.

---

## 20. One Sentence Summary Worth Memorizing

Inheritance access level can only ever demote a member's reachability moving down a chain never restore it back to a wider level than it already reached at an earlier link.

---

## 21. Key Takeaways

- The keyword before a base class name in an inheritance declaration is itself an access level: public protected or private.
- **public inheritance** keeps the base's public members public and its protected members protected in the derived class.
- **protected inheritance** demotes the base's public members to protected in the derived class.
- **private inheritance** demotes both the base's public and protected members to private in the derived class.
- A base class's actual private members stay unreachable from the derived class no matter which inheritance access level is chosen.
- public inheritance preserves an honest is-a relationship which matters once base class pointers are used for runtime polymorphism in Module 15.
- If the access level keyword is left out of a class inheritance declaration it defaults to private inheritance.
