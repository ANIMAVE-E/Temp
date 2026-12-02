# vector

*C++ › STL Containers*

Source: https://algorithmxlr8.io/languages/cpp/module-19-stl-containers/cpp-vector

The very first container worth learning is **std::vector** a dynamically resizable array that has become the default choice for storing a sequence of values in real C++ code far more often than any other container. Module 8's fixed size arrays and Module 17's new[] both had a size fixed once and for all at creation. vector removes that limitation entirely.

---

## 1. Declaring and Creating a vector

std::vector declares a vector holding elements of type T exactly the way any other class template gets instantiated. A vector starts out empty by default and grows automatically as elements are added to it with no need to decide a fixed size up front the way Module 8's arrays required.

![A vector of three integers growing to hold a fourth element after push_back is called showing its dynamic resizing behavior](images/cpp-vector/1789105481475-291297834.png)

*A vector grows automatically as elements are added rather than needing a fixed size decided up front.*

```cpp
#include <vector>

std::vector<int> numbers; // starts empty
std::vector<int> scores = {90, 85, 78}; // starts with three elements
std::vector<int> zeros(5, 0); // five elements, each initialized to 0
```

---

## 2. Adding Elements With push_back

push_back adds a new element to the end of a vector growing it by one automatically. This is the single most common way elements get added to a vector and it handles resizing the underlying storage internally without the caller ever needing to think about it.

```cpp
std::vector<int> numbers;
numbers.push_back(10);
numbers.push_back(20);
numbers.push_back(30);
// numbers now holds 10 20 30
```

---

## 3. Accessing Elements

A vector supports the same square bracket indexing Module 8's arrays already used along with an at() function that does the same thing but throws an exception if the index is out of range instead of silently reading invalid memory the way plain indexing does.

```cpp
std::vector<int> numbers = {10, 20, 30};
std::cout << numbers[0] << std::endl;    // 10, no bounds checking
std::cout << numbers.at(0) << std::endl; // 10, same result but bounds checked
// numbers.at(10); // throws std::out_of_range, numbers[10] would be undefined behavior instead
```

> **at() trades a small amount of speed for real safety**
>
> at() checks the index against the vector's actual size every single time it is called which costs a small amount of performance compared to plain square bracket indexing. Many real codebases still prefer at() specifically in code where an out of bounds index would otherwise be a silent and hard to trace bug.

---

## 4. Checking Size and Emptiness

size() returns how many elements a vector currently holds and empty() returns true when a vector holds no elements at all. This is a common check before accessing an element to make sure one actually exists.

```cpp
std::vector<int> numbers = {10, 20, 30};
std::cout << numbers.size() << std::endl;  // 3
std::cout << numbers.empty() << std::endl; // 0, false

std::vector<int> emptyVec;
std::cout << emptyVec.empty() << std::endl; // 1, true
```

---

## 5. Removing the Last Element

pop_back removes the last element from a vector shrinking its size by one. Unlike push_back it does not take any argument and it does not return the removed value either. Calling back() first is the way to read the last value before removing it.

```cpp
std::vector<int> numbers = {10, 20, 30};
int last = numbers.back(); // reads the last element first, 30
numbers.pop_back();         // removes it, numbers is now 10 20
```

---

## 6. Iterating Over a vector

A vector supports the range based for loop introduced in Module 6 which is the clearest and most common way to visit every element in order. It also supports plain indexed access through a traditional for loop exactly the way Module 8's arrays did.

```cpp
std::vector<int> numbers = {10, 20, 30};

for (int n : numbers) { // range based, reads each value
    std::cout << n << " ";
}

for (int i = 0; i < numbers.size(); i++) { // indexed, also common
    std::cout << numbers[i] << " ";
}
```

---

## 7. How a vector Grows Underneath

A vector does not reallocate its underlying storage on every single push_back. Instead it typically doubles its internal capacity whenever it runs out of room which keeps the average cost of adding an element very low even though any individual push_back that triggers a reallocation is comparatively more expensive.

| Operation | Typical cost |
|---|---|
| push_back when there is room | Very fast |
| push_back that triggers reallocation | Slower, but this happens rarely as the vector grows |
| Accessing by index | Very fast, constant time regardless of size |
| Inserting or removing in the middle | Slow, every following element has to shift |

---

## 8. Inserting and Erasing at a Specific Position

insert and erase can add or remove an element at any position inside a vector not just at the end though both are considerably more expensive than push_back and pop_back since every element after the affected position has to shift over to make or fill the gap.

```cpp
std::vector<int> numbers = {10, 20, 30};
numbers.insert(numbers.begin() + 1, 15); // 10 15 20 30
numbers.erase(numbers.begin());          // 15 20 30, first element removed
```

---

## 9. A Second Worked Example: Building a Vector From User Style Input

A small function collecting a sequence of scores one at a time and computing their average shows a vector used the way it most commonly gets used in real code growing dynamically as new values arrive without knowing the final count ahead of time.

```cpp
#include <iostream>
#include <vector>
double average(std::vector<double>& scores) {
    double sum = 0;
    for (double s : scores) sum += s;
    return scores.empty() ? 0 : sum / scores.size();
}

int main() {
    std::vector<double> scores;
    scores.push_back(85.5);
    scores.push_back(92.0);
    scores.push_back(78.5);
    std::cout << average(scores) << std::endl;
    return 0;
}
```

---

## 10. A Third Worked Example: A Vector of Custom Objects

A vector holding Car objects directly rather than pointers shows the container working with any type at all exactly the way Module 18's templates promised storing full objects by value with each one getting its own independent copy inside the vector's storage.

```cpp
#include <iostream>
#include <string>
#include <vector>
class Car {
public:
    std::string brand;
    int speed = 0;
};

int main() {
    std::vector<Car> fleet;
    Car car1;
    car1.brand = "Toyota";
    fleet.push_back(car1);

    Car car2;
    car2.brand = "Honda";
    fleet.push_back(car2);

    for (const Car& car : fleet) {
        std::cout << car.brand << std::endl;
    }
    return 0;
}
```

---

## 11. Common Mistakes with vector

- Using square bracket indexing with an out of bounds index which is undefined behavior rather than a safe checked error.
- Calling pop_back or back on an empty vector which is also undefined behavior since there is nothing there to remove or read.
- Inserting or erasing in the middle of a large vector repeatedly without considering whether a different container would fit the access pattern better.
- Holding a raw pointer or reference into a vector's elements across a call that might cause it to reallocate internally.

---

## 12. A Fourth Worked Example: Removing an Element by Value

Removing a specific value rather than a specific position requires first finding it. This preview uses a simple loop here and Module 20's std::find covers a cleaner algorithm based way to do exactly the same search.

```cpp
std::vector<int> numbers = {10, 20, 30, 40};

for (int i = 0; i < numbers.size(); i++) {
    if (numbers[i] == 30) {
        numbers.erase(numbers.begin() + i);
        break;
    }
}
// numbers is now 10 20 40
```

---

## 13. clear() Empties a vector Entirely

clear() removes every element from a vector at once leaving it empty without destroying the vector variable itself, which is a common way to reset a vector for reuse rather than declaring a brand new one.

```cpp
std::vector<int> numbers = {10, 20, 30};
numbers.clear();
std::cout << numbers.size() << std::endl; // 0
```

---

## 14. A Fifth Worked Example: Reserving Capacity Ahead of Time

reserve() tells a vector to allocate enough internal capacity for a known number of elements up front which can avoid several intermediate reallocations entirely when the final size is already known before any elements are actually added.

```cpp
std::vector<int> numbers;
numbers.reserve(1000); // allocates capacity once instead of growing repeatedly
for (int i = 0; i < 1000; i++) {
    numbers.push_back(i);
}
```

---

## 15. One Sentence Summary Worth Memorizing

vector is the default sequence container for a reason since it stays fast for indexed access and for adding to the end while only becoming slow for the specific case of inserting or removing in the middle.

---

## 16. A Quick Self Check

Before choosing vector by default for a new piece of data it is still worth confirming the access pattern genuinely fits mostly reading by index or appending to the end since the very next few topics cover containers that beat vector badly once that pattern changes.

Keep that check in mind through every container the rest of this module introduces.

---

## 17. A Final Note Before Moving On

Every remaining container in this module gets compared back to vector's own behavior since it is the baseline every C++ developer already knows well by the time they reach it.

---

## 18. Key Takeaways

- **std::vector** is a dynamically resizable array and the default sequence container in most everyday C++ code.
- push_back adds an element to the end and pop_back removes the last one and both run in roughly constant time on average.
- size() and empty() report how many elements a vector currently holds.
- Indexing with [] performs no bounds checking while at() does and throws an exception when the index is invalid.
- Inserting or erasing in the middle of a vector is considerably slower than adding or removing at the end.
- A vector's internal storage can reallocate as it grows which invalidates any raw pointer or reference held into it across that reallocation.
