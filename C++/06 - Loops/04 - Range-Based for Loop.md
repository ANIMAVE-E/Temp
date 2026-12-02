# Range-Based for Loop

*C++ › Loops*

Source: https://algorithmxlr8.io/languages/cpp/module-6-loops/cpp-range-based-for-loop

Iterating over a collection with an index means managing a counter, getting the bounds right and indexing correctly on every access. The **range-based for loop**, added in C++11, removes all three concerns.  
  
You name a variable and a collection, and the loop hands you each element in turn. There is no index to get wrong and no bound to check.

---

## 1. The Shape

The syntax is `for (declaration : range)`. On each iteration the declared variable is bound to the next element of the range, and the loop ends when the elements run out.

![A range-based for loop binding a variable to each element in turn with no index and no bounds check](images/cpp-range-based-for-loop/1785587863095-132718101.png)

*No counter, no comparison, no indexing, which removes an entire category of bug.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> nums = {10, 20, 30, 40};

    // range-based
    for (int n : nums) {
        cout << n << " ";
    }
    cout << endl;

    // the traditional equivalent
    for (size_t i = 0; i < nums.size(); i++) {
        cout << nums[i] << " ";
    }
    cout << endl;

    return 0;
}
```

---

## 2. By Value Means a Copy

Declaring the loop variable by value creates a **copy** of each element. Modifying it changes the copy and leaves the collection untouched, which catches people out the first time they try to update elements in place.

![A by value loop variable holding a copy of each element compared with a reference bound to the element itself](images/cpp-range-based-for-loop/1785587863095-15177309.png)

*By value copies. By reference refers. Only one of them can modify the collection.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> nums = {1, 2, 3};

    for (int n : nums) {
        n *= 2;                // modifies the copy only
    }
    // nums is still {1, 2, 3}

    for (int& n : nums) {
        n *= 2;                // modifies the element
    }
    // nums is now {2, 4, 6}

    for (int n : nums) cout << n << " ";
    cout << endl;
    return 0;
}
```

---

## 3. const auto& Is the Default You Want

For reading elements, `const auto&` is the right declaration in almost every case. The reference avoids copying, which matters a great deal for strings and objects, and the `const` documents that the loop does not modify anything.

![A const reference avoiding a copy while preventing modification, making it the safe default for read only loops](images/cpp-range-based-for-loop/1785587863096-354594406.png)

*No copy and no accidental modification, at no cost.*

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

int main() {
    vector<string> names = {"Asha", "Ravindra", "Priya"};

    for (const auto& name : names) {   // no copies made
        cout << name << endl;
    }

    for (auto& name : names) {          // modifying
        name += "!";
    }

    for (auto name : names) {           // copies every string, wasteful
        cout << name << endl;
    }

    return 0;
}
```

| Declaration | Copies | Can modify | Use for |
|---|---|---|---|
| const auto& | No | No | Reading, the usual default |
| auto& | No | Yes | Modifying elements in place |
| auto | Yes | Copy only | Small types, or when a copy is wanted |

---

## 4. What It Works On

A range-based for works on anything that provides `begin()` and `end()`, which covers raw arrays, every standard container, `std::string` and initialiser lists. It also works on your own types once they provide those two functions.

![Raw arrays, standard containers and any type providing begin and end all being valid ranges](images/cpp-range-based-for-loop/1785587863096-184312865.png)

*The requirement is a pair of functions, not a particular class.*

```cpp
#include <iostream>
#include <vector>
#include <map>
#include <string>
using namespace std;

int main() {
    int arr[] = {1, 2, 3};
    for (int n : arr) cout << n;
    cout << endl;

    string s = "hello";
    for (char c : s) cout << c << '-';
    cout << endl;

    map<string, int> ages = {{"Asha", 24}, {"Ravindra", 31}};
    for (const auto& [name, age] : ages) {     // structured binding, C++17
        cout << name << " is " << age << endl;
    }

    for (int n : {5, 10, 15}) cout << n << " ";
    cout << endl;

    return 0;
}
```

Note that a raw array works only where its size is known at compile time. An array that has decayed to a pointer, such as one passed into a function, has no length information and cannot be used as a range.

---

## 5. Do Not Modify the Container While Iterating

Adding or removing elements during a range-based for is **undefined behaviour**. The loop holds internal iterators, and an operation such as `push_back` can reallocate the underlying storage, leaving those iterators pointing at freed memory.

![Adding or removing elements during iteration invalidating the loop's internal iterators and producing undefined behaviour](images/cpp-range-based-for-loop/1785587863096-83765900.png)

*Changing the size of the container pulls the ground out from under the loop.*

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

int main() {
    vector<int> nums = {1, 2, 3, 4, 5};

    // undefined behaviour, do not do this
    // for (int n : nums) {
    //     if (n == 3) nums.push_back(99);
    // }

    // remove elements properly
    nums.erase(remove_if(nums.begin(), nums.end(),
                         [](int n) { return n % 2 == 0; }),
               nums.end());

    for (int n : nums) cout << n << " ";
    cout << endl;    // 1 3 5
    return 0;
}
```

> **It often appears to work**
>
> A small vector may have spare capacity, so push_back does not reallocate and nothing visibly breaks. The same code fails once the container is larger, which is the worst kind of bug to track down.

---

## 6. Key Takeaways

- A **range-based for loop** binds a variable to each element in turn, removing the counter, the bound and the indexing.
- Declaring the variable **by value copies** each element, so modifying it does not change the collection.
- **const auto&** is the right default for reading, avoiding copies and documenting that nothing is modified. Use `auto&` to modify in place.
- It works on **anything with begin and end**, including raw arrays of known size, standard containers and strings.
- **Adding or removing elements while iterating is undefined behaviour**, and it frequently appears to work until the container grows.

---
