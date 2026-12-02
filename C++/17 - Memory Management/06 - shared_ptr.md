# shared_ptr

*C++ › Memory Management*

Source: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-shared-ptr

unique_ptr enforces exactly one owner for an object which is exactly right for many designs but too restrictive for others. Sometimes several different parts of a program genuinely need to share ownership of the same object at once with none of them individually responsible for knowing when it is safe to delete. **shared_ptr** is the tool built for exactly that situation.

---

## 1. What shared_ptr Actually Is

std::shared_ptr keeps a running reference count of how many shared_ptr instances currently point at the same object. Every time a shared_ptr is copied that count goes up. Every time one is destroyed that count goes down. Only when the count reaches zero does shared_ptr actually delete the object which directly solves the multiple dangling pointer scenario the Dangling Pointers topic warned about.

![Two separate shared_ptr instances both pointing at the same Car object with a reference count of two tracking how many owners currently exist](images/cpp-shared-ptr/1788934769136-211445412.png)

*shared_ptr tracks how many owners currently exist and only deletes the object once that count reaches zero.*

```cpp
#include <memory>

auto carPtr1 = std::make_shared<Car>(); // reference count is 1
{
    auto carPtr2 = carPtr1; // copy, reference count becomes 2
    carPtr2->speed = 60;
} // carPtr2 destroyed, reference count drops back to 1, the Car is NOT deleted yet

carPtr1->speed = 70; // still valid, carPtr1 still owns the Car
// reference count drops to 0 and the Car is finally deleted once carPtr1 also goes out of scope
```

---

## 2. Creating One With make_shared

std::make_shared is the preferred way to create a shared_ptr exactly the way make_unique was preferred for unique_ptr. It is also more efficient than shared_ptr(new Car()) since it can allocate the object and its reference count tracking together in one single allocation instead of two separate ones.

```cpp
auto carPtr = std::make_shared<Car>(); // preferred, more efficient than shared_ptr<Car>(new Car())
```

---

## 3. shared_ptr Can Be Copied Freely

Unlike unique_ptr copying a shared_ptr is completely normal and expected. Each copy simply increments the shared reference count and every copy is an equally valid owner of the same underlying object with none of them more special than the others.

```cpp
auto carPtr1 = std::make_shared<Car>();
auto carPtr2 = carPtr1; // fine, both now share ownership, count is 2
auto carPtr3 = carPtr1; // fine, count is 3
std::cout << carPtr1.use_count() << std::endl; // 3
```

---

## 4. Checking the Current Reference Count

use_count() returns exactly how many shared_ptr instances currently share ownership of the object which is a genuinely useful tool while learning or debugging even though it is rarely relied on for actual program logic in real production code.

---

## 5. The Overhead shared_ptr Carries

shared_ptr is not free. Maintaining a thread safe reference count adds real runtime overhead compared to a plain unique_ptr or a raw pointer. When shared ownership is not genuinely needed unique_ptr is almost always the better default choice specifically because it avoids this overhead entirely.

| Smart pointer | Ownership model | Relative overhead |
|---|---|---|
| unique_ptr | Exactly one owner | Minimal, close to a raw pointer |
| shared_ptr | Multiple shared owners with a reference count | Higher, due to the reference counting itself |

---

## 6. A Second Worked Example: A Shared Cache Entry

A CacheEntry shared between a Cache object and any client code currently using it shows a genuine real world case for shared ownership. The entry should not be deleted while any client is still actively using it even if the cache itself decides to evict it in the meantime.

```cpp
#include <string>
#include <memory>
class CacheEntry {
public:
    std::string data;
};

class Cache {
public:
    std::shared_ptr<CacheEntry> get() { return entry; }

private:
    std::shared_ptr<CacheEntry> entry = std::make_shared<CacheEntry>();
};

int main() {
    Cache cache;
    auto clientCopy = cache.get(); // client now shares ownership too
    // even if the cache internally discarded its own reference, clientCopy keeps the entry alive
    return 0;
}
```

---

## 7. A Third Worked Example: Shared Ownership Across a Tree Structure

A simple graph structure where multiple parent nodes might need to reference the same shared child node shows shared_ptr solving an ownership problem that unique_ptr genuinely could not model at all since unique_ptr only ever allows exactly one owner.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
class TreeNode {
public:
    std::string name;
};

int main() {
    auto sharedChild = std::make_shared<TreeNode>();
    sharedChild->name = "Shared Leaf";

    std::vector<std::shared_ptr<TreeNode>> parents;
    parents.push_back(sharedChild); // parent 1 shares ownership
    parents.push_back(sharedChild); // parent 2 also shares ownership
    std::cout << sharedChild.use_count() << std::endl; // 3, sharedChild plus two entries in parents
    return 0;
}
```

---

## 8. Common Mistakes with shared_ptr

- Reaching for shared_ptr by default when unique_ptr would have modeled the real ownership more accurately and more efficiently.
- Writing shared_ptr(new Car()) instead of the more efficient make_shared().
- Assuming shared_ptr has no runtime cost at all when it genuinely does carry more overhead than unique_ptr or a raw pointer.
- Creating a reference cycle between two shared_ptr instances which the next topic on weak_ptr explains how to avoid.

---

## 9. A Fourth Worked Example: Shared Ownership Across Threads Previewed

shared_ptr's reference count itself is thread safe which becomes genuinely important once Module 24 introduces multithreading. Two threads can each hold their own shared_ptr to the same object and safely destroy their own copy without any risk of a race condition on the underlying delete.

---

## 10. Passing shared_ptr to a Function

A function that only needs temporary access should still accept a raw pointer or reference rather than a shared_ptr by value since copying a shared_ptr needlessly increments and decrements its reference count adding overhead for no real benefit when ownership was never actually being shared with that function.

```cpp
#include <iostream>
#include <string>
#include <memory>
class Car {
public:
    std::string brand;
    int speed;
};

void useCarTemporarily(Car* car) { car->speed = 60; } // no unnecessary copy

int main() {
    auto carPtr = std::make_shared<Car>();
    useCarTemporarily(carPtr.get());
    return 0;
}
```

---

## 11. A Fifth Worked Example: Observing the Count Change Live

Printing use_count() at several points in a small program makes the reference counting mechanism this topic describes fully observable rather than something that has to be taken on faith.

```cpp
auto a = std::make_shared<Car>();
std::cout << a.use_count() << std::endl; // 1
{
    auto b = a;
    std::cout << a.use_count() << std::endl; // 2
}
std::cout << a.use_count() << std::endl; // back to 1
```

---

## 12. shared_ptr and Polymorphism

Exactly like unique_ptr a shared_ptr can hold a Derived object and dynamic binding through it works correctly as long as the base class has a virtual destructor. Multiple shared_ptr instances can then share ownership of that same polymorphic object safely.

---

## 13. Resetting a shared_ptr

reset() on a shared_ptr decrements the current reference count by one and optionally starts pointing at a new object instead. If that decrement brings the count to zero the previously owned object is deleted immediately.

```cpp
auto carPtr = std::make_shared<Car>();
carPtr.reset(); // count drops, if it reaches zero the Car is deleted right here
```

---

## 14. Common Mistakes Revisited With Concrete Fixes

- Passing a shared_ptr by value into a function that only needed temporary access, the fix is passing get() or a reference instead.
- Creating two independent shared_ptr instances from the same raw pointer instead of copying one existing shared_ptr since that creates two separate reference counts that both try to delete the same object.

```cpp
Car* raw = new Car();
std::shared_ptr<Car> a(raw);
// std::shared_ptr<Car> b(raw); // BUG: separate reference count, double delete waiting to happen
std::shared_ptr<Car> b = a; // correct, shares the same reference count
```

---

## 15. Where This Module Goes Next

The final topic in this module covers weak_ptr, a companion to shared_ptr that observes a shared object without adding to its reference count at all, solving a specific problem shared_ptr on its own cannot: a reference cycle between two objects that would otherwise never reach a count of zero.

---

## 16. A Sixth Worked Example: A Notification Subscriber List

A Publisher holding shared_ptr references to its Subscribers shows a realistic case where the publisher and its subscribers might otherwise be destroyed in an order that would be unsafe with raw pointers. Shared ownership guarantees each subscriber stays alive as long as anything still needs it.

```cpp
class Subscriber { public: void notify() { std::cout << "Notified" << std::endl; } };

class Publisher {
public:
    void addSubscriber(std::shared_ptr<Subscriber> s) { subscribers.push_back(s); }
    void notifyAll() { for (auto& s : subscribers) s->notify(); }
private:
    std::vector<std::shared_ptr<Subscriber>> subscribers;
};
```

---

## 17. One Sentence Summary Worth Memorizing

shared_ptr keeps an object alive for as long as at least one owner still needs it and frees it automatically the instant the very last owner lets go.

The Publisher example above is exactly the kind of design where shared_ptr earns its overhead by solving a real ownership problem cleanly.

---

## 18. A Closing Thought on Shared Ownership

Shared ownership is a genuinely powerful tool once a design truly calls for it and a genuinely confusing one when reached for out of habit instead of necessity.

---

## 19. Key Takeaways

- **shared_ptr** tracks a reference count and only deletes its owned object once that count reaches zero.
- std::make_shared is the preferred and more efficient way to create one over shared_ptr(new Type()).
- Unlike unique_ptr a shared_ptr can be freely copied with every copy incrementing the shared reference count.
- use_count() reports how many shared_ptr instances currently share ownership of an object.
- shared_ptr carries more runtime overhead than unique_ptr due to its reference counting so unique_ptr remains the better default when shared ownership is not genuinely needed.
- shared_ptr solves ownership situations unique_ptr cannot model at all such as multiple parents sharing one child node.
