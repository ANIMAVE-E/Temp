# Friend Classes

*C++ › OOP - Encapsulation and Friend Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-16-oop-encapsulation-and-friend-functions/cpp-friend-classes

The previous topic granted one specific function access to a class's private members. C++ also allows granting that same access to every member function of an entire other class at once. That is called a **friend class** and it is the same idea as a friend function scaled up to a whole class.

---

## 1. Declaring a Friend Class

A class grants friendship to an entire other class by writing friend class followed by that other class's name inside its own body. Every single member function of the friend class can then reach the granting class's private and protected members directly.

```cpp
class Engine {
    friend class Car; // Car's member functions can all reach Engine's private members

public:
    Engine(int hp) : horsepower(hp) {}

private:
    int horsepower;
};

class Car {
public:
    void printEngineSpecs(const Engine& engine) {
        std::cout << "Horsepower: " << engine.horsepower << std::endl; // fine, Car is a friend
    }
};
```

---

## 2. Why This Is Even Broader Than a Friend Function

A friend function grants access to exactly one named function. A friend class grants access to every current and future member function of that class without needing to list each one individually. That convenience is also exactly why a friend class should be used even more sparingly than a friend function since the surface area it opens up is much larger and easier to lose track of.

| Feature | Friend function | Friend class |
|---|---|---|
| Grants access to | One specific function | Every member function of a whole class |
| Declared with | friend returnType functionName(...) | friend class ClassName |
| Typical use | An operator overload needing private access | Two classes that are tightly coupled by design |

---

## 3. A Realistic Use Case

A friend class tends to make sense when two classes are genuinely tightly coupled by design such as a container class and its own dedicated iterator class where the iterator legitimately needs to reach the container's internal storage directly to work at all. Reaching for a friend class between two otherwise unrelated classes just to avoid writing proper getters is the same poor style warning the previous topic gave about friend functions only amplified.

> **Friendship still is not mutual and still is not inherited**
>
> Engine being a friend of Car in a reversed example would not make Car automatically a friend of Engine and neither relationship would pass down automatically to a class that derives from either one. Each direction of friendship needs its own explicit declaration exactly like with friend functions.

---

## 4. A Class Can Have Multiple Friend Classes

Nothing limits a class to declaring only one friend class. Engine could grant friendship to both Car and MaintenanceTool at once if both genuinely needed the same level of internal access with each friend class declaration listed as its own separate line inside Engine's body.

```cpp
class Engine {
    friend class Car;
    friend class MaintenanceTool; // a second friend class, perfectly legal

private:
    int horsepower;
};
```

---

## 5. A Second Worked Example: A Builder Class Assembling a Product

A ProductBuilder class declared as a friend of Product shows the pattern used for a common real design where a dedicated builder class needs direct access to set up a product's private fields step by step before the fully assembled object is handed back to ordinary calling code.

```cpp
class Product {
    friend class ProductBuilder;

public:
    void show() { std::cout << name << " costs " << price << std::endl; }

private:
    std::string name;
    double price;
};

class ProductBuilder {
public:
    Product build(std::string n, double p) {
        Product prod;
        prod.name = n;   // fine, ProductBuilder is a friend
        prod.price = p;  // fine
        return prod;
    }
};
```

---

## 6. A Third Worked Example: A Test Class Reaching Into Internal State

A common real use for a friend class shows up in testing where a dedicated test helper class is granted friendship purely so its tests can verify a class's private internal state directly without needing to add extra getters to production code that exist for no other reason than testing.

```cpp
class Counter {
    friend class CounterTest; // exists purely so tests can verify internal state

public:
    void increment() { count++; }

private:
    int count = 0;
};

class CounterTest {
public:
    bool verifyCountIsZero(Counter& c) { return c.count == 0; } // reaches private count directly
};
```

---

## 7. Common Mistakes with Friend Classes

- Making two classes friends of each other by habit when only one direction of access is actually needed.
- Reaching for a friend class where a proper public interface would have modeled the relationship more honestly.
- Forgetting that a friend class declaration only affects the exact class named rather than any class that happens to inherit from it.
- Granting friendship to a class purely for testing purposes without recognizing the extra surface area that permanently exists in production code.

---

## 8. A Fourth Worked Example: A Factory Class

A ShapeFactory class granted friendship by Circle shows a common design where object creation itself is deliberately centralized. The factory can set up a Circle's private fields directly while every other piece of code outside the factory still only ever sees Circle's public interface.

```cpp
class Circle {
    friend class ShapeFactory;

public:
    double getArea() const { return 3.14159 * radius * radius; }

private:
    double radius;
};

class ShapeFactory {
public:
    Circle createCircle(double r) {
        Circle c;
        c.radius = r; // fine, ShapeFactory is a friend
        return c;
    }
};
```

---

## 9. Friend Classes Compared to Inheritance

It is worth being clear that friend and inheritance are unrelated mechanisms. Inheritance from Module 14 lets a derived class reuse and extend a base class's members through an is-a relationship. A friend class instead gets a one time explicit grant of access to another otherwise unrelated class's private data without forming any is-a relationship at all.

---

## 10. One Sentence Summary Worth Memorizing

A friend class earns its place when two classes are deliberately and tightly coupled by design such as a factory or a dedicated test helper rather than as a shortcut around writing a proper public interface.

---

## 11. A Fifth Worked Example: An Observer Needing Internal Access

A GameState class granting friendship to a dedicated SaveSystem class shows a design where only one specific class in a whole codebase is trusted to serialize an object's raw internal fields directly while every other class still only interacts with GameState through its normal public functions.

```cpp
class GameState {
    friend class SaveSystem;

public:
    void updateScore(int points) { score += points; }

private:
    int score = 0;
};

class SaveSystem {
public:
    void save(GameState& state) {
        std::cout << "Saving score: " << state.score << std::endl; // direct access
    }
};
```

---

## 12. Common Mistakes Revisited With a Concrete Fix

Granting friendship to a class simply because it happens to use another class frequently is a common overreach. The fix is checking whether that frequent user genuinely needs private access or whether it would work just as well through the public interface like any other caller.

---

## 13. A Sixth Worked Example: A Memento Style Snapshot Class

A TextEditor class granting friendship to a Snapshot class shows a real undo history design where Snapshot needs to capture and later restore TextEditor's exact private state without exposing that raw state to any other part of the program.

```cpp
class Snapshot;

class TextEditor {
    friend class Snapshot;
public:
    void type(std::string s) { content += s; }
private:
    std::string content;
};

class Snapshot {
public:
    void capture(TextEditor& editor) { saved = editor.content; }
    void restore(TextEditor& editor) { editor.content = saved; }
private:
    std::string saved;
};
```

---

## 14. Friend Classes and Encapsulation Recap

Module 16's own Encapsulation Principles topic argued for a small deliberate public interface. A friend class is the one place this course deliberately steps outside that boundary and it is worth treating every friend class declaration as evidence the design genuinely needed it rather than as a routine convenience.

---

## 15. Quick Reference Table for This Topic

| Situation | Typical fix |
|---|---|
| A builder needs to assemble a product's private fields | Friend class for the builder |
| A test needs to verify internal state | Friend class for a dedicated test helper |
| Two unrelated classes just happen to interact often | Public interface, not a friend class |

---

## 16. Common Mistakes with Friend Classes

- Making two classes friends of each other by habit when only one direction of access is actually needed.
- Granting friendship where a proper public interface would have modeled the relationship more honestly.
- Forgetting a friend class declaration only affects the exact class named and never anything that inherits from it.

---

## 17. One Sentence Summary Worth Memorizing

A friend class earns its place only when two classes are deliberately and tightly coupled by design rather than as a convenient shortcut around a proper interface.

---

## 18. Where This Leaves Module 16

Static Members closes out this module next by covering a different way for data to be shared, not through a deliberate access exception but through belonging to the class itself rather than to any one object.

That closes out the encapsulation side of this module before moving on to how data itself can be shared across every object of a class.

---

## 19. A Closing Thought on Deliberate Coupling

A friend class relationship is really a small piece of design documentation in itself. It tells a future reader exactly which two classes were always meant to be this tightly linked and nothing else in the codebase should assume the same privilege.

---

## 20. Key Takeaways

- A **friend class** grants every member function of another class access to a class's private and protected members.
- It is declared inside the granting class as friend class followed by the other class's name.
- A friend class opens a much wider surface than a friend function so it should be used even more sparingly.
- A class can declare more than one friend class if genuinely needed.
- A friend class tends to be justified when two classes are genuinely and deliberately tightly coupled by design such as a builder or a dedicated test helper.
