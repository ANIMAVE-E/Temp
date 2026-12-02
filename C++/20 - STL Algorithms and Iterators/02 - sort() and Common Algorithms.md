# sort() and Common Algorithms

*C++ › STL Algorithms and Iterators*

Source: https://algorithmxlr8.io/languages/cpp/module-20-stl-algorithms-and-iterators/cpp-sort-and-common-algorithms

Iterators exist to let algorithms work across any container generically. **std::sort** is the single most commonly used STL algorithm and the clearest demonstration of exactly why iterators matter. It sorts a vector a deque or a plain array all through the exact same function.

---

## 1. Sorting With std::sort

std::sort takes two iterators marking a range's beginning and its position one past the end and sorts everything between them in ascending order by default. It is declared in the  header which needs to be included before it can be used.

![An unsorted vector holding 30 10 20 being transformed into 10 20 30 after std::sort is called on its begin and end iterators](images/cpp-sort-and-common-algorithms/1789151209258-882735811.png)

*std::sort takes a begin and end iterator pair and sorts everything between them in place.*

```cpp
#include <algorithm>
#include <vector>

std::vector<int> numbers = {30, 10, 20};
std::sort(numbers.begin(), numbers.end());

for (int n : numbers) {
    std::cout << n << " "; // 10 20 30
}
```

---

## 2. Sorting Part of a Range

Since std::sort just takes two iterators it is not limited to sorting an entire container at once. Passing an iterator range that only covers part of a vector sorts only that portion and leaves everything before and after it untouched.

```cpp
std::vector<int> numbers = {5, 30, 10, 20, 1};
std::sort(numbers.begin() + 1, numbers.begin() + 4); // sorts only positions 1 through 3
// numbers becomes 5 10 20 30 1
```

---

## 3. Custom Sort Order With a Comparator

std::sort accepts an optional third argument: a function that decides how two elements compare. It lets std::sort order elements in descending order or by any custom rule at all instead of just the default ascending order. Module 20's Lambda Expressions topic covers the cleanest way to write one of these inline.

```cpp
bool descending(int a, int b) { return a > b; }

std::vector<int> numbers = {30, 10, 20};
std::sort(numbers.begin(), numbers.end(), descending);
// numbers becomes 30 20 10
```

---

## 4. std::reverse

std::reverse takes the same begin and end iterator pair style and reverses the order of every element between them in place. It is another simple but genuinely common everyday algorithm.

```cpp
std::vector<int> numbers = {1, 2, 3};
std::reverse(numbers.begin(), numbers.end());
// numbers becomes 3 2 1
```

---

## 5. std::count

std::count returns how many elements in a range equal a specific value taking the familiar begin and end iterator pair plus the value being counted as a third argument.

```cpp
std::vector<int> numbers = {1, 2, 2, 3, 2};
int count = std::count(numbers.begin(), numbers.end(), 2);
std::cout << count << std::endl; // 3
```

---

## 6. std::max_element and std::min_element

std::max_element and std::min_element return an iterator pointing at the largest or smallest value in a range rather than the value itself. The actual value has to be reached by dereferencing the returned iterator.

```cpp
std::vector<int> numbers = {5, 30, 10, 20};
auto maxIt = std::max_element(numbers.begin(), numbers.end());
std::cout << *maxIt << std::endl; // 30
```

---

## 7. Every Algorithm Shares the Same Two Iterator Pattern

> **Learning one algorithm's shape teaches the rest**
>
> Nearly every STL algorithm follows the exact same begin and end iterator pattern shown throughout this topic sometimes with an extra argument or two for a value or a comparator. Once that shared shape clicks picking up a new algorithm from the standard library documentation becomes far faster.

---

## 8. A Second Worked Example: Sorting a Vector of Custom Objects

Sorting a vector of Student objects by grade shows std::sort combined with a comparator function working on a custom type exactly the way Module 18's templates already promised generic code would.

```cpp
struct Student { std::string name; int grade; };

bool byGrade(const Student& a, const Student& b) {
    return a.grade > b.grade; // highest grade first
}

std::vector<Student> students = {{"Amit", 85}, {"Priya", 95}, {"Rex", 78}};
std::sort(students.begin(), students.end(), byGrade);
// students is now ordered Priya, Amit, Rex
```

---

## 9. A Third Worked Example: Finding the Range's Extremes at Once

std::minmax_element returns both the minimum and maximum in a single pass over a range through one function call. That makes it more efficient than calling min_element and max_element separately when both values are genuinely needed together.

```cpp
std::vector<int> numbers = {5, 30, 10, 20};
auto result = std::minmax_element(numbers.begin(), numbers.end());
std::cout << *result.first << " " << *result.second << std::endl; // 5 30
```

---

## 10. Common Mistakes with sort() and Common Algorithms

- Forgetting to include  before using std::sort or any of its companions.
- Dereferencing the result of max_element or min_element without first checking the range was not empty.
- Writing a comparator function that does not produce a strict weak ordering which can cause std::sort to behave unpredictably.
- Assuming std::sort returns a new sorted copy when it actually sorts the original range in place.

---

## 11. A Fourth Worked Example: Checking If a Range Is Already Sorted

std::is_sorted takes the familiar begin and end iterator pair and returns true or false without actually sorting anything, a genuinely useful check before deciding whether a more expensive sort call is even needed at all.

```cpp
std::vector<int> numbers = {1, 2, 3};
std::cout << std::is_sorted(numbers.begin(), numbers.end()) << std::endl; // 1, true
```

---

## 12. std::accumulate for Summing a Range

std::accumulate declared in the separate  header adds up every value in a range starting from a given initial value, replacing a hand written loop that manually tracks a running total.

```cpp
#include <numeric>

std::vector<int> numbers = {1, 2, 3, 4};
int total = std::accumulate(numbers.begin(), numbers.end(), 0);
std::cout << total << std::endl; // 10
```

---

## 13. A Fifth Worked Example: Removing Elements That Match a Condition

std::remove_if paired with a container's own erase does not actually resize anything on its own. It moves the elements that should stay to the front and returns an iterator marking where the leftover junk begins so erase can remove it in one final step.

```cpp
std::vector<int> numbers = {1, 2, 3, 4, 5, 6};
auto newEnd = std::remove_if(numbers.begin(), numbers.end(), [](int n) { return n % 2 == 0; });
numbers.erase(newEnd, numbers.end());
// numbers is now 1 3 5
```

---

## 14. Common Mistakes Revisited With Concrete Fixes

- Calling remove_if alone and expecting the vector to shrink automatically when the fix is always pairing it with erase afterward.
- Writing a comparator backward such as returning true when a should come after b when the fix is testing it against two known values by hand before trusting it in a real sort.

---

## 15. A Quick Reference for This Topic

| Algorithm | What it does |
|---|---|
| sort | Orders a range in place |
| reverse | Reverses a range in place |
| count | Counts matching elements |
| max_element and min_element | Return an iterator to the extreme value |
| is_sorted | Checks whether a range is already sorted |
| accumulate | Sums a range starting from an initial value |

---

## 16. One Sentence Summary Worth Memorizing

Learning std::sort's begin end and optional comparator shape teaches the shape nearly every other STL algorithm follows too.

---

## 17. A Sixth Worked Example: Chaining Two Algorithms Together

Sorting a range first and then checking its extremes shows two algorithms from this topic composing naturally in the exact order a real task would actually need them.

```cpp
std::vector<int> numbers = {5, 2, 8, 1};
std::sort(numbers.begin(), numbers.end());
std::cout << numbers.front() << " " << numbers.back() << std::endl; // 1 8
```

---

## 18. A Final Note Before Moving On

Searching right after this topic covers std::find and its relatives in the same depth this topic gave sorting.

---

## 19. Key Takeaways

- **std::sort** takes a begin and end iterator pair and sorts that range in place in ascending order by default.
- A custom comparator passed as a third argument lets std::sort order elements by any rule at all.
- std::reverse std::count std::max_element and std::min_element all follow the same begin and end iterator pattern.
- max_element and min_element return an iterator to the extreme value not the value itself.
- Nearly every STL algorithm shares this same two iterator shape which makes learning new ones progressively faster.
