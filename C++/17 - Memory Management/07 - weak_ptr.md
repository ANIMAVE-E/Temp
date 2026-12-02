# weak_ptr

*C++ › Memory Management*

Source: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-weak-ptr

shared_ptr solves multiple ownership cleanly except for one specific case it cannot handle on its own: two objects holding shared_ptr references to each other. **weak_ptr** is the tool designed exactly to break that specific problem.

---

## 1. The Reference Cycle Problem

If a Parent object holds a shared_ptr to a Child and that Child also holds a shared_ptr back to its Parent neither object's reference count can ever reach zero even after every other part of the program has stopped using both of them. Each one is still being kept alive by the other permanently leaking both objects.

![A Parent shared_ptr owning a Child object which itself holds a shared_ptr back to the Parent forming a reference cycle that never reaches zero](images/cpp-weak-ptr/1788934979624-288368333.png)

*Two objects holding shared_ptr references to each other keep each other alive forever forming a reference cycle neither can escape on its own.*

```cpp
#include <memory>
class Child;

class Parent {
public:
    std::shared_ptr<Child> child;
};

class Child {
public:
    std::shared_ptr<Parent> parent; // creates a cycle with Parent's own shared_ptr to Child
};

int main() {
    auto parent = std::make_shared<Parent>();
    auto child = std::make_shared<Child>();
    parent->child = child;
    child->parent = parent;
    return 0;
} // neither object is ever destroyed, both leak permanently
```

---

## 2. What weak_ptr Actually Is

std::weak_ptr observes an object managed by a shared_ptr without owning it and without adding to its reference count at all. Breaking one side of the relationship shown above with a weak_ptr instead of a shared_ptr lets the reference count actually reach zero once every real owner is gone.

![The same Parent and Child relationship but with Child holding a weak_ptr back to Parent instead of a shared_ptr breaking the cycle entirely](images/cpp-weak-ptr/1788934980587-563958041.png)

*Replacing one side of a cycle with weak_ptr breaks the cycle since a weak_ptr never contributes to the reference count.*

```cpp
#include <memory>
class Child;

class Parent {
public:
    std::shared_ptr<Child> child;
};

class Child {
public:
    std::weak_ptr<Parent> parent; // observes Parent without owning it, breaks the cycle
};

int main() {
    auto parent = std::make_shared<Parent>();
    auto child = std::make_shared<Child>();
    parent->child = child;
    child->parent = parent; // weak_ptr assignment, does not increase Parent's reference count
    return 0;
} // both objects are correctly destroyed once they go out of scope
```

---

## 3. A weak_ptr Cannot Be Used Directly

A weak_ptr has no arrow operator or dereference operator of its own since the object it observes might already be gone. It has to be converted into a temporary shared_ptr first through the lock() function which either succeeds if the object is still alive or returns an empty shared_ptr if it has already been destroyed.

```cpp
std::weak_ptr<Parent> weakParent = child->parent;

if (auto locked = weakParent.lock()) { // succeeds only if Parent still exists
    std::cout << "Parent is still alive" << std::endl;
} else {
    std::cout << "Parent has been destroyed" << std::endl;
}
```

---

## 4. Checking Whether the Observed Object Still Exists

expired() offers a quicker check than lock() when only the existence of the object matters and not actually using it right away. It returns true once the object being observed has already been destroyed and false while it is still alive.

```cpp
std::weak_ptr<Parent> weakParent = child->parent;

if (weakParent.expired()) {
    std::cout << "Already gone" << std::endl;
} else {
    std::cout << "Still around" << std::endl;
}
```

> **A subtle timing note worth knowing**
>
> expired() and then a separate lock() call afterward is technically not perfectly safe in genuinely multithreaded code since the object could be destroyed in the gap between the two calls. lock() alone already handles this correctly in one atomic step which is why it is generally the safer choice over checking expired() first.

---

## 5. weak_ptr Does Not Keep the Object Alive

This is the entire point of weak_ptr and it is worth restating plainly. Creating a weak_ptr to an object never prevents that object's shared_ptr reference count from reaching zero and never delays its destruction even for a moment. It only provides a safe way to check afterward whether the object happened to still be alive.

---

## 6. A Second Worked Example: An Observer That Outlives Its Subject

A CacheObserver holding a weak_ptr to a CacheEntry shows weak_ptr used for exactly the situation it is meant for: observing something that might legitimately be cleaned up at any time without the observer itself needing to keep it alive artificially.

```cpp
class CacheEntry { public: std::string data = "cached value"; };

class CacheObserver {
public:
    CacheObserver(std::shared_ptr<CacheEntry> entry) : watched(entry) {}

    void checkStatus() {
        if (auto entry = watched.lock()) {
            std::cout << "Entry still cached: " << entry->data << std::endl;
        } else {
            std::cout << "Entry was evicted" << std::endl;
        }
    }

private:
    std::weak_ptr<CacheEntry> watched; // does not keep the entry alive on its own
};
```

---

## 7. A Third Worked Example: A Tree With Parent Pointers

A TreeNode holding shared_ptr children but a weak_ptr back to its own parent shows the classic tree structure pattern where ownership flows in one direction only downward from parent to child while the upward parent pointer stays a pure observation that never contributes to keeping anything alive.

```cpp
class TreeNode : public std::enable_shared_from_this<TreeNode> {
public:
    std::vector<std::shared_ptr<TreeNode>> children; // owns its children
    std::weak_ptr<TreeNode> parent;                  // observes its parent, does not own it

    void addChild(std::shared_ptr<TreeNode> child) {
        child->parent = shared_from_this();
        children.push_back(child);
    }
};
```

---

## 8. Common Mistakes with weak_ptr

- Trying to dereference a weak_ptr directly instead of converting it to a shared_ptr through lock() first.
- Forgetting to check whether lock() actually succeeded before using the shared_ptr it returns.
- Using shared_ptr on both sides of a naturally cyclic relationship such as a parent and child pointing at each other.
- Checking expired() and then calling lock() separately in multithreaded code instead of relying on lock() alone.

---

## 9. A Fourth Worked Example: A Weak Cache Reference

A cache that stores weak_ptr instead of shared_ptr to its entries lets the actual owner elsewhere in the program decide when an entry truly goes away rather than the cache itself artificially keeping it alive just by holding a reference to it.

```cpp
class ImageCache {
public:
    void store(std::string key, std::shared_ptr<std::string> image) {
        cache[key] = image; // weak_ptr, does not extend the image's lifetime
    }
    std::shared_ptr<std::string> get(std::string key) {
        return cache[key].lock(); // empty if the real owner already let it go
    }
private:
    std::map<std::string, std::weak_ptr<std::string>> cache;
};
```

---

## 10. weak_ptr Adds a Small Amount of Overhead Too

A weak_ptr shares the same underlying control block a shared_ptr uses to track its reference count so creating one is cheap but it is not entirely free. This overhead is rarely worth worrying about compared to the correctness problem weak_ptr solves.

---

## 11. Common Mistakes Revisited With Concrete Fixes

- Storing a shared_ptr in a cache and being surprised entries never get cleaned up, the fix is switching the cache to weak_ptr as shown above.
- Forgetting a parent to child tree needs weak_ptr on the upward pointer specifically or the whole tree leaks permanently.

---

## 12. A Fifth Worked Example: A Callback Registry That Cannot Outlive Its Owner

A Widget registering itself with a global event system through a weak_ptr avoids a subtle bug where the event system might otherwise call back into a Widget that has already been destroyed, since lock() naturally fails once the Widget is gone rather than crashing on a dangling pointer.

```cpp
class Widget : public std::enable_shared_from_this<Widget> {
public:
    void handleClick() { std::cout << "Clicked" << std::endl; }
};

class EventSystem {
public:
    void registerWidget(std::shared_ptr<Widget> w) { observers.push_back(w); }
    void fireClick() {
        for (auto& weak : observers) {
            if (auto widget = weak.lock()) widget->handleClick();
        }
    }
private:
    std::vector<std::weak_ptr<Widget>> observers;
};
```

---

## 13. enable_shared_from_this Briefly Explained

A class needs to inherit from std::enable_shared_from_this to safely hand out a shared_ptr or weak_ptr to itself from inside one of its own member functions the way Widget and TreeNode both did earlier in this topic. Without it calling shared_from_this would either fail to compile or produce undefined behavior.

---

## 14. weak_ptr and the Rest of This Module

weak_ptr closes out Module 17's coverage of manual and modern memory management together. Stack and heap explained where memory lives. new and delete explained how heap memory is controlled directly. Leaks and dangling pointers explained the two ways that direct control commonly goes wrong. The three smart pointer topics explained how modern C++ automates that control safely.

---

## 15. One Sentence Summary Worth Memorizing

weak_ptr observes a shared_ptr managed object without owning it which is exactly the tool needed whenever two objects would otherwise keep each other alive forever.

---

## 16. A Quick Reference Across All Three Smart Pointers

| Smart pointer | Ownership | Adds to reference count |
|---|---|---|
| unique_ptr | Exactly one owner | Not applicable, no counting |
| shared_ptr | Multiple shared owners | Yes |
| weak_ptr | No ownership at all | No |

---

## 17. A Quick Self Check

Before adding a shared_ptr member to a class it is worth asking whether the object being pointed at might itself ever end up owning a shared_ptr back to this same class. If the answer is yes weak_ptr belongs on at least one side of that relationship.

---

## 18. This Topic Closes Out Module 17

Every piece of manual and automated memory management this course covers now sits in one place. Module 18 shifts entirely away from memory and toward templates, the tool that lets a single class or function work across many different types at once.

Carrying this full picture forward makes every future class design decision about ownership feel deliberate rather than accidental.

---

## 19. Key Takeaways

- **weak_ptr** observes an object managed by a shared_ptr without owning it and without adding to its reference count.
- A reference cycle between two shared_ptr instances prevents either object from ever being destroyed and weak_ptr breaks that cycle.
- lock() converts a weak_ptr into a temporary shared_ptr which is empty if the observed object has already been destroyed.
- expired() offers a quick existence check but lock() alone is the safer choice in multithreaded code.
- A parent to child tree relationship commonly uses shared_ptr downward for ownership and weak_ptr upward to avoid a cycle.
- weak_ptr never keeps an object alive. It only provides a safe way to check whether it still is.
