# Introduction to STL

*C++ › STL Containers*

Source: https://algorithmxlr8.io/languages/cpp/module-19-stl-containers/cpp-introduction-to-stl

Module 18 built a Stack class template and a LinkedList node type entirely from scratch to show exactly how class templates work underneath. Real C++ code almost never needs to write these from scratch at all since the **Standard Template Library** already provides thoroughly tested versions of nearly every common data structure and algorithm imaginable.

---

## 1. What the STL Actually Is

The STL is a collection of class templates and function templates that ships as part of the C++ standard library itself. It is organized around three cooperating pieces: containers that store data and algorithms that operate on that data and iterators that let algorithms work with containers without needing to know each container's internal details.

![The Standard Template Library made up of containers like vector map and set and algorithms like sort find and count and iterators connecting the two together](images/cpp-introduction-to-stl/1789105407741-928108467.png)

*Containers store data and algorithms operate on it and iterators are the common language that lets algorithms work with any container.*

---

## 2. Why the STL Exists

Every generic Stack Box or LinkedList Module 18 built by hand was a genuine learning exercise but a production quality version of any of them needs far more care around edge cases performance and correctness than most projects can afford to spend rewriting from scratch. The STL's containers have already had decades of real world testing and optimization behind them.

---

## 3. Containers: Where Data Lives

A **container** is a class template that stores a collection of values exactly the same role Module 18's Stack and Box templates played. std::vector std::map std::set and std::stack are all containers each organizing its stored data differently and offering different tradeoffs which the rest of this module covers one at a time.

---

## 4. Algorithms: What Operates on That Data

An **algorithm** in the STL sense is a function template such as std::sort or std::find that performs a common operation across a range of elements. Module 20 covers algorithms properly but it is worth knowing now that they are written once and work across nearly every container type rather than being tied to one specific container.

---

## 5. Iterators: The Glue Between Containers and Algorithms

An **iterator** is an object that points to a position inside a container and knows how to move to the next position acting like a generalized pointer. Iterators are what let the exact same std::sort function work on a vector a list or an array without std::sort needing any special knowledge about each container's internal layout. Module 20 covers iterators in full.

---

## 6. The  Header and Friends

Every STL container lives in its own header file that has to be included before that container can be used such as  for std::vector or  for std::map. Every container also lives inside the std namespace exactly like std::cout and std::string already have throughout this entire course.

```cpp
#include <string>
#include <vector>
#include <map>
#include <iostream>

int main() {
    std::vector<int> numbers;
    std::map<std::string, int> scores;
    return 0;
}
```

---

## 7. STL Containers Are Themselves Class Templates

Every single STL container is built using exactly the class template techniques Module 18 covered in depth. std::vector and std::vector are two separate instantiations of the same vector class template exactly the way Box and Box were two separate instantiations of the Box template built by hand earlier.

---

## 8. Choosing the Right Container

Different containers exist because no single data structure is optimal for every situation. A vector is fast to access by index but slower to insert in the middle. A list is fast to insert anywhere but slow to access by index. Choosing the right container for a given situation is exactly what the remaining topics in this module are designed to teach.

| Need | A strong starting choice |
|---|---|
| Fast access by index most of the time | vector |
| Frequent insertion in the middle | list |
| Looking values up by a key quickly | map or unordered_map |
| Only ever adding or removing from one end | stack or queue |

---

## 9. A Second Worked Example: A Simple Program Using Several STL Pieces

A tiny program storing student names in a vector and printing them out shows the STL's core pieces working together in the smallest possible example before the rest of this module goes deeper into any one container.

```cpp
#include <vector>
#include <string>
#include <iostream>

int main() {
    std::vector<std::string> students = {"Amit", "Priya", "Rex"};

    for (const std::string& name : students) { // range based for loop from Module 6
        std::cout << name << std::endl;
    }
    return 0;
}
```

---

## 10. Common Mistakes When Starting With the STL

- Forgetting to include the specific header a container needs such as  or .
- Reaching for a familiar container like vector out of habit when the actual access pattern would suit a different container far better.
- Assuming every STL container behaves identically underneath just because they share a similar looking interface.
- Writing a hand rolled data structure from scratch when a thoroughly tested STL container already solves the exact same problem.

---

## 11. The STL Predates Modern C++ but Still Anchors It

The STL's core design dates back to the mid 1990s yet its fundamental containers algorithms and iterators shape still sits at the heart of C++ today. Every modern feature Module 23 covers builds on top of this same foundation rather than replacing it.

---

## 12. A Third Worked Example: Swapping One Container for Another

Changing students from a vector to a different container barely touches the rest of the program below since the range based for loop and the general shape of the code stay the same regardless of which specific container is actually storing the data.

```cpp
#include <list>
#include <string>
#include <iostream>

int main() {
    std::list<std::string> students = {"Amit", "Priya", "Rex"}; // swapped from vector
    for (const std::string& name : students) {
        std::cout << name << std::endl;
    }
    return 0;
}
```

---

## 13. One Sentence Summary Worth Memorizing

The STL exists so that reliable well tested containers and algorithms almost never need to be reinvented from scratch and this module covers the containers side of that promise in depth.

---

## 14. STL Containers Share a Common Interface

Most STL containers offer the same handful of function names such as size() empty() begin() and end() regardless of how differently they actually store data underneath. Learning that shared shape once here pays off across every container the rest of this module covers.

| Function | What it does across most containers |
|---|---|
| size() | Returns how many elements are currently stored |
| empty() | Returns true if no elements are stored |
| begin() and end() | Return iterators marking the start and the position just past the last element |

---

## 15. A Fourth Worked Example: Two Containers Working Together

A small program using a vector to collect raw scores and a map to tally how many students earned each grade shows two different STL containers cooperating naturally inside the same function, each one doing the job it is genuinely best suited for.

```cpp
#include <vector>
#include <map>
#include <iostream>

int main() {
    std::vector<int> scores = {85, 90, 78, 92, 85};
    std::map<int, int> tally;
    for (int s : scores) tally[s]++;
    for (auto& entry : tally) {
        std::cout << entry.first << ": " << entry.second << std::endl;
    }
    return 0;
}
```

---

## 16. Common Mistakes Revisited With Concrete Fixes

- Forgetting the header for a container that is only used briefly deep inside a function when the fix is always adding the include at the top regardless of how small the usage is.
- Sticking with vector everywhere purely out of familiarity even once a program's actual access pattern clearly calls for a different container.

---

## 17. Where This Module Goes From Here

vector right after this topic covers the single most commonly used container in depth. list and deque then cover alternatives built for different insertion patterns. map unordered_map set and unordered_set cover lookup by key. stack and queue close the module out with two containers built around a single access rule each.

---

## 18. A Quick Self Check

Before reaching for a hand written data structure it is worth checking the standard library first since an STL container already covers the overwhelming majority of everyday storage needs a real program runs into.

---

## 19. One Sentence Closing Thought

Learning the STL well is one of the highest leverage investments a C++ learner can make since it pays off in nearly every real program written from this point forward.

---

## 20. A Final Note Before Moving On

Every remaining topic in this module builds directly on the vocabulary this one just introduced so it is worth reading it once more if any of the three core pieces still feel unclear.

---

## 21. Key Takeaways

- The **STL** provides thoroughly tested containers algorithms and iterators as part of the standard library.
- A **container** stores data and an **algorithm** operates on it and an **iterator** connects the two together generically.
- Every STL container needs its own specific header included before it can be used.
- STL containers are themselves class templates built using exactly the techniques Module 18 already covered.
- Different containers exist because no single data structure is optimal for every access pattern which is exactly why choosing the right one matters.
