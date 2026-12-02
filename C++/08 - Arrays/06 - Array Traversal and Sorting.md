# Array Traversal and Sorting

*C++ › Arrays*

Source: https://algorithmxlr8.io/languages/cpp/module-8-arrays/cpp-array-traversal-and-sorting

Having stored a collection, the two things you do with it most are walking through it and putting it in order. C++ gives you several ways to traverse and one very good way to sort.  
  
The theme of this topic is that the standard library's algorithms are almost always better than anything you would write by hand, and they work on raw arrays as readily as on containers.

---

## 1. Three Ways to Traverse

An index loop, a range-based for and a pointer or iterator loop all visit every element. They differ in how much bookkeeping you have to do and in whether you have access to the index.

![Index loops, range-based for and iterator loops all visiting every element by different means](images/cpp-array-traversal-and-sorting/1785588604988-76755662.png)

*Pick the one that gives you exactly what the body needs and no more.*

```cpp
#include <iostream>
#include <array>
using namespace std;

int main() {
    array<int, 5> arr = {10, 20, 30, 40, 50};

    for (size_t i = 0; i < arr.size(); i++)      // index available
        cout << i << ":" << arr[i] << " ";
    cout << endl;

    for (int n : arr) cout << n << " ";           // simplest
    cout << endl;

    for (auto it = arr.begin(); it != arr.end(); ++it)  // generic
        cout << *it << " ";
    cout << endl;

    return 0;
}
```

Use the range-based form unless you genuinely need the index. It cannot go out of bounds and there is nothing to get wrong.

---

## 2. Sorting With std::sort

`std::sort` from `<algorithm>` takes a begin and an end and sorts in place. It works on raw arrays, `std::array` and `std::vector` alike, because all three provide the iterators it needs.

![An unsorted range passed to std::sort and coming back sorted in place](images/cpp-array-traversal-and-sorting/1785588604989-9161691.png)

*One call, in place, and it works on any random access range.*

```cpp
#include <iostream>
#include <algorithm>
#include <array>
#include <vector>
using namespace std;

int main() {
    int raw[5] = {42, 7, 19, 3, 88};
    sort(begin(raw), end(raw));

    array<int, 5> arr = {42, 7, 19, 3, 88};
    sort(arr.begin(), arr.end());

    vector<int> vec = {42, 7, 19, 3, 88};
    sort(vec.begin(), vec.end());

    for (int n : vec) cout << n << " ";
    cout << endl;    // 3 7 19 42 88
    return 0;
}
```

---

## 3. Sorting in a Different Order

A third argument supplies a **comparator**, a callable returning `true` when its first argument should come before its second. That is what lets you sort descending, or sort structs by a chosen field.

![The default comparison producing ascending order while a custom comparator produces any order you define](images/cpp-array-traversal-and-sorting/1785588604989-573082270.png)

*The comparator answers one question: should a come before b?*

```cpp
#include <iostream>
#include <algorithm>
#include <vector>
#include <string>
using namespace std;

struct Person { string name; int age; };

int main() {
    vector<int> nums = {3, 1, 4, 1, 5};
    sort(nums.begin(), nums.end(), greater<int>());     // descending

    vector<Person> people = {{"Asha", 24}, {"Ravindra", 31}, {"Priya", 19}};
    sort(people.begin(), people.end(),
         [](const Person& a, const Person& b) { return a.age < b.age; });

    for (const auto& p : people) cout << p.name << " ";
    cout << endl;    // Priya Asha Ravindra
    return 0;
}
```

> **The comparator must be a strict weak ordering**
>
> It has to return false when the two arguments are equivalent. Writing <= instead of < breaks that rule and can crash std::sort rather than merely producing a wrong order.

---

## 4. Searching

On an unsorted range, finding an element means checking each one, which is linear. On a **sorted** range, binary search halves the remaining candidates each step and is logarithmic, which is dramatically faster on anything large.

![A linear find on unsorted data compared with a logarithmic binary search on sorted data](images/cpp-array-traversal-and-sorting/1785588604990-850687657.png)

*Sorting once pays for itself immediately if you search more than a few times.*

```cpp
#include <iostream>
#include <algorithm>
#include <vector>
using namespace std;

int main() {
    vector<int> v = {5, 3, 9, 1, 7};

    auto it = find(v.begin(), v.end(), 9);
    if (it != v.end()) cout << "found at " << (it - v.begin()) << endl;

    sort(v.begin(), v.end());
    cout << binary_search(v.begin(), v.end(), 7) << endl;   // 1

    auto lb = lower_bound(v.begin(), v.end(), 7);            // where it is
    cout << (lb - v.begin()) << endl;

    return 0;
}
```

`binary_search` tells you whether the value is present. `lower_bound` tells you where it is or where it would go, which is usually more useful.

---

## 5. Do Not Write Your Own Sort

`std::sort` is an introsort: quicksort that switches to heapsort when recursion gets too deep and to insertion sort on small ranges. It is guaranteed `n log n`, heavily optimised and extensively tested.

![A hand written bubble sort being slow and error prone compared with the standard library's tested implementation](images/cpp-array-traversal-and-sorting/1785588604990-749335403.png)

*Writing one is a useful exercise. Shipping one is not.*

```cpp
#include <algorithm>
#include <vector>
using namespace std;

int main() {
    vector<int> v = {5, 2, 8, 1};

    // useful for learning, not for production
    for (size_t i = 0; i < v.size(); i++)
        for (size_t j = 0; j + 1 < v.size() - i; j++)
            if (v[j] > v[j+1]) swap(v[j], v[j+1]);

    sort(v.begin(), v.end());    // faster, correct, one line
    return 0;
}
```

- `std::sort` for a general sort, guaranteed n log n
- `std::stable_sort` when equal elements must keep their relative order
- `std::partial_sort` when you only need the top few
- `std::nth_element` when you only need one position correct

---

## 6. Key Takeaways

- **Range-based for** is the default traversal. Use an index loop only when the body genuinely needs the index.
- **std::sort** works on raw arrays, std::array and vector alike, and sorts in place.
- A **comparator** as a third argument gives any ordering, and it must be a strict weak ordering or the sort can crash.
- **find** is linear on unsorted data and **binary_search** is logarithmic on sorted data.
- The standard algorithms are **faster and more correct** than a hand written sort, and `std::sort` is an introsort with guaranteed n log n behaviour.

---
