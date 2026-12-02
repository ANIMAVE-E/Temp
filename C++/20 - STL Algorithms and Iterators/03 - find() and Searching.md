# find() and Searching

*C++ › STL Algorithms and Iterators*

Source: https://algorithmxlr8.io/languages/cpp/module-20-stl-algorithms-and-iterators/cpp-find-and-searching

The previous topic's manual iterator loop walking a vector to locate a value is such a common task that the STL provides a dedicated algorithm for it. **std::find** is the standard tool for searching a range and this topic covers it alongside its closest relatives.

---

## 1. Searching With std::find

std::find takes a begin and end iterator pair plus a value to search for and returns an iterator pointing at the first matching element. If nothing in the range matches it returns the end iterator itself which is exactly how a caller checks whether the search actually succeeded.

![A sequence of four elements where std::find locates 30 as the matching target and returns an iterator pointing directly at it](images/cpp-find-and-searching/1789151523816-792265690.png)

*std::find returns an iterator to the first matching element or the end iterator if nothing in the range matches.*

```cpp
#include <algorithm>
#include <vector>

std::vector<int> numbers = {10, 20, 30, 40};
auto it = std::find(numbers.begin(), numbers.end(), 30);

if (it != numbers.end()) {
    std::cout << "Found at position " << (it - numbers.begin()) << std::endl;
} else {
    std::cout << "Not found" << std::endl;
}
```

---

## 2. Checking End Is the Standard Pattern

Comparing the result against end() is the universal way to check whether std::find succeeded across every container that supports it. This same pattern already showed up with map's own find() member function in Module 19 which follows an almost identical shape to std::find here.

---

## 3. std::find_if: Searching With a Condition

std::find_if works exactly like std::find except its third argument is a predicate function returning true or false instead of a plain value to match against. It finds the first element for which that predicate returns true rather than the first element equal to some specific value.

```cpp
bool isEven(int n) { return n % 2 == 0; }

std::vector<int> numbers = {1, 3, 5, 8, 9};
auto it = std::find_if(numbers.begin(), numbers.end(), isEven);

if (it != numbers.end()) {
    std::cout << "First even number: " << *it << std::endl; // 8
}
```

---

## 4. std::binary_search: Fast Search on a Sorted Range

std::binary_search checks whether a value exists in a range using the same binary search technique many algorithms courses teach by hand and it runs far faster than std::find for a large range. It only works correctly if the range is already sorted which is an easy detail to overlook.

```cpp
std::vector<int> sorted = {10, 20, 30, 40, 50};
bool found = std::binary_search(sorted.begin(), sorted.end(), 30);
std::cout << found << std::endl; // 1, true
```

> **binary_search only tells you yes or no**
>
> Unlike std::find binary_search returns a plain bool rather than an iterator so it cannot report where a value was found. std::lower_bound covered next is the tool to reach for when the actual position matters.

---

## 5. std::lower_bound and std::upper_bound

std::lower_bound returns an iterator to the first element not less than a given value in a sorted range. std::upper_bound returns an iterator to the first element strictly greater than it. Together they are the building blocks binary_search itself is implemented on top of.

```cpp
std::vector<int> sorted = {10, 20, 30, 40};
auto it = std::lower_bound(sorted.begin(), sorted.end(), 25);
std::cout << *it << std::endl; // 30, the first value not less than 25
```

---

## 6. Searching a map or set Directly

std::find still technically works on a map or set but it checks every element one at a time from the beginning which throws away the fast lookup those containers were built to provide. Module 19 already covered the correct approach: calling find() as a member function directly on the map or set itself instead.

```cpp
std::set<int> numbers = {10, 20, 30};
// std::find(numbers.begin(), numbers.end(), 20); // works but slow, checks one at a time
numbers.find(20); // correct, uses the set's own fast internal search instead
```

---

## 7. A Second Worked Example: Finding a Student by Name

Searching a vector of Student objects for one matching name shows std::find_if applied to a custom type. It is a task std::find alone could not handle since there is no single obvious value to compare a whole Student object against directly.

```cpp
struct Student { std::string name; int grade; };

std::vector<Student> students = {{"Amit", 85}, {"Priya", 95}};

bool isPriya(const Student& s) { return s.name == "Priya"; }

auto it = std::find_if(students.begin(), students.end(), isPriya);
if (it != students.end()) {
    std::cout << it->grade << std::endl; // 95
}
```

---

## 8. A Third Worked Example: Counting How Many Match a Condition

std::count_if pairs the counting idea from the previous topic with the condition based searching idea from this one. It counts how many elements in a range satisfy a predicate rather than how many equal one specific value.

```cpp
bool isPassing(int grade) { return grade >= 60; }

std::vector<int> grades = {45, 72, 88, 55, 91};
int passing = std::count_if(grades.begin(), grades.end(), isPassing);
std::cout << passing << std::endl; // 3
```

---

## 9. Common Mistakes with find() and Searching

- Forgetting to compare the result of find or find_if against end() before dereferencing it.
- Calling binary_search or lower_bound on a range that is not actually sorted which produces unreliable results.
- Using std::find on a map or set instead of that container's own much faster member find function.
- Confusing find's plain value match with find_if's predicate based match and passing the wrong kind of third argument.

---

## 10. A Fourth Worked Example: Verifying a Condition Across an Entire Range

std::all_of checks whether every single element in a range satisfies a predicate rather than finding just one. std::any_of and std::none_of round out the same family checking whether at least one or exactly zero elements satisfy it.

```cpp
bool isPositive(int n) { return n > 0; }

std::vector<int> numbers = {5, 3, 8, 2};
bool allPositive = std::all_of(numbers.begin(), numbers.end(), isPositive);
std::cout << allPositive << std::endl; // 1, true
```

---

## 11. One Sentence Summary Worth Memorizing

find and find_if locate a single match while binary_search lower_bound and upper_bound trade a sorted requirement for real speed on large ranges.

---

## 12. A Fifth Worked Example: Searching a Sorted Range for the Insert Position

lower_bound answers a genuinely practical question beyond a plain existence check. It reports exactly where a new value would need to go to keep a sorted vector sorted which is exactly how a sorted insert function gets built.

```cpp
std::vector<int> sorted = {10, 20, 40, 50};
int newValue = 30;
auto pos = std::lower_bound(sorted.begin(), sorted.end(), newValue);
sorted.insert(pos, newValue);
// sorted is now 10 20 30 40 50
```

---

## 13. Common Mistakes Revisited With Concrete Fixes

- Calling binary_search on an unsorted range and trusting a false result that was actually just wrong when the fix is always sorting first or confirming sortedness before relying on it.
- Writing a predicate for find_if that has side effects beyond a plain true or false answer which makes the search harder to reason about.

---

## 14. A Quick Self Check

Before writing a manual loop to search for something it helps to check this topic's table of algorithms first since one of them almost always already covers the exact need more clearly and more reliably than a hand rolled loop.

---

## 15. A Quick Reference for This Topic

| Function | Needs sorted input | Returns |
|---|---|---|
| find | No | Iterator to first match or end() |
| find_if | No | Iterator to first match satisfying a predicate |
| binary_search | Yes | true or false |
| lower_bound and upper_bound | Yes | Iterator to an insertion boundary |

---

## 16. Where This Module Goes Next

Lambda Expressions right after this topic covers writing small functions inline exactly where an algorithm like find_if needs one instead of declaring a separate named function every time.

---

## 17. One Sentence Closing Thought

Reaching for the STL's own search functions instead of a hand written loop keeps intent obvious and keeps performance characteristics well understood by any future reader.

---

## 18. A Final Note Before Moving On

Every search technique covered here reappears constantly once Module 21 starts pairing algorithms with error handling for the cases where a search genuinely fails to find anything at all.

Recognizing that connection early makes the transition into exception handling feel like a natural continuation rather than a fresh unrelated topic.

---

## 19. Key Takeaways

- **std::find** searches a range for a specific value and returns an iterator to the first match or end() if nothing matches.
- **std::find_if** searches using a predicate function instead of a plain value.
- **std::binary_search** lower_bound and upper_bound all require a sorted range and run much faster than a plain linear search.
- A map or set should always be searched through its own member find function rather than std::find.
- std::count_if extends the counting idea to a condition rather than a fixed value.
