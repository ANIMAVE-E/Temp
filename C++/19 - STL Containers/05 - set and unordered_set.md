# set and unordered_set

*C++ › STL Containers*

Source: https://algorithmxlr8.io/languages/cpp/module-19-stl-containers/cpp-set-and-unordered-set

std::map from the previous topic paired every key with a separate value. Sometimes only the uniqueness itself matters and no separate value needs to be attached at all. **std::set** and **std::unordered_set** store a collection of unique values directly following the exact same sorted versus hashed distinction map and unordered_map already established.

---

## 1. What a set Actually Stores

A std::set stores a collection of values where every value is guaranteed unique and automatically kept sorted. Inserting a value that already exists in the set simply does nothing at all rather than creating a duplicate entry which is exactly the behavior the diagram below shows.

![A set holding 10 20 and 30 where inserting 20 a second time is silently ignored since it already exists](images/cpp-set-and-unordered-set/1789106067065-381016833.png)

*A set automatically rejects a duplicate insertion since every value it holds is guaranteed unique.*

```cpp
#include <set>

std::set<int> numbers;
numbers.insert(30);
numbers.insert(10);
numbers.insert(20);
numbers.insert(10); // ignored, 10 is already in the set

for (int n : numbers) { // 10 20 30, sorted order automatically
    std::cout << n << " ";
}
```

---

## 2. Checking Membership

find() works on a set exactly the way it worked on a map returning an iterator to the value if it exists or end() if it does not. count() also works the same way here returning 1 if the value is present and 0 if it is not since a set can never hold the same value twice.

```cpp
std::set<int> numbers = {10, 20, 30};

if (numbers.count(20)) {
    std::cout << "20 is in the set" << std::endl;
}
```

---

## 3. std::unordered_set: Faster but Unsorted

std::unordered_set follows the exact same pattern unordered_map already established: a hash table underneath instead of a sorted tree meaning typically faster lookups but no guaranteed iteration order at all. The same tradeoff between map and unordered_map from the previous topic applies here without any real difference.

```cpp
#include <unordered_set>

std::unordered_set<std::string> visitedPages;
visitedPages.insert("home");
visitedPages.insert("about");
visitedPages.insert("home"); // ignored, already present
std::cout << visitedPages.size() << std::endl; // 2
```

| Container | Order | Typical lookup speed |
|---|---|---|
| set | Always sorted | Slower, logarithmic time |
| unordered_set | No guaranteed order | Faster, close to constant time on average |

---

## 4. Removing a Value

erase() removes a value from either container by its actual value rather than by a position doing nothing at all if that value was never present in the first place exactly the way erase() behaved on map and unordered_map.

```cpp
std::set<int> numbers = {10, 20, 30};
numbers.erase(20);
// numbers now holds 10 30
```

---

## 5. A set Has No Square Bracket Operator

Unlike map a set does not support square bracket access at all since there is no separate value to read or write only membership itself. insert() find() and erase() are the primary ways a set actually gets used day to day.

---

## 6. A Second Worked Example: Removing Duplicates From a List of Values

A common everyday use for set is deduplication. Inserting every value from a vector into a set lets the set's own uniqueness guarantee automatically discard every repeat without writing any manual duplicate checking logic at all.

```cpp
std::vector<int> withDuplicates = {1, 3, 2, 3, 1, 4, 2};
std::set<int> unique(withDuplicates.begin(), withDuplicates.end());

for (int n : unique) { // 1 2 3 4, sorted and deduplicated in one step
    std::cout << n << " ";
}
```

---

## 7. A Third Worked Example: Tracking Seen Items Efficiently

An unordered_set tracking which usernames have already been registered shows the container used for exactly the job it fits best: a fast membership check with no need for any ordering or any separate value attached to each entry at all.

```cpp
#include <unordered_set>

class UserRegistry {
public:
    bool registerUser(std::string username) {
        if (registered.count(username)) return false; // already taken
        registered.insert(username);
        return true;
    }

private:
    std::unordered_set<std::string> registered;
};
```

---

## 8. Common Mistakes with set and unordered_set

- Trying to use square bracket access on a set which does not exist at all since there is no separate value to index into.
- Assuming insert adds a duplicate value when a set actually silently ignores it instead.
- Reaching for set by default when unordered_set would offer faster membership checks since sorted order was never actually needed.
- Forgetting that erase takes an actual value on a set rather than a position the way it might on a sequence container.

---

## 9. A Fourth Worked Example: Finding Common Elements Between Two Collections

A small intersection function using a set to check membership shows set combined naturally with a vector to solve a genuinely common problem efficiently rather than comparing every pair of elements from two separate collections by hand.

```cpp
std::vector<int> findCommon(std::vector<int>& a, std::vector<int>& b) {
    std::set<int> setA(a.begin(), a.end());
    std::vector<int> common;
    for (int x : b) {
        if (setA.count(x)) common.push_back(x);
    }
    return common;
}
```

---

## 10. set and unordered_set Compared to map and unordered_map

| Container | Stores | Sorted |
|---|---|---|
| map | Key value pairs | Yes |
| unordered_map | Key value pairs | No |
| set | Unique values only | Yes |
| unordered_set | Unique values only | No |

---

## 11. One Sentence Summary Worth Memorizing

A set is really just a map that only cares about the keys and never needed a separate value attached to any of them at all.

---

## 12. A Fifth Worked Example: Tracking Unique Visitors

An unordered_set tracking which visitor IDs have already been counted today shows the exact pattern real analytics style code relies on, a fast membership check that silently ignores a repeat visit rather than counting it twice.

```cpp
class VisitorTracker {
public:
    void recordVisit(int visitorId) { uniqueVisitors.insert(visitorId); }
    int totalUnique() { return uniqueVisitors.size(); }

private:
    std::unordered_set<int> uniqueVisitors;
};
```

---

## 13. Common Mistakes Revisited With Concrete Fixes

- Trying numbers[0] on a set which does not compile at all since square bracket access does not exist for either set type.
- Reaching for set when unordered_set would have offered faster membership checks since sorted iteration was never actually needed.

---

## 14. A Quick Self Check

Before reaching for map with a value that never actually gets used for anything beyond marking presence it is worth checking whether set would express the real intent more directly.

---

## 15. Where This Module Goes Next

stack and queue right after this topic close out Module 19 by covering two containers built around a single strict access rule rather than the flexible lookup and iteration every container so far has offered.

---

## 16. One Sentence Closing Thought

Reaching for set or unordered_set whenever a problem is really about membership rather than mapping keeps intent obvious to any future reader of the code.

---

## 17. A Final Note Before Moving On

Both set types round out the key based half of this module's container lineup. The remaining topic covers a very different shape of container entirely built around order of access rather than uniqueness or key lookup.

---

## 18. A Quick Reference for This Topic

| Function | What it does |
|---|---|
| insert() | Adds a value, silently ignored if it already exists |
| find() and count() | Check membership safely |
| erase() | Removes a value by the value itself |

---

## 19. A Closing Thought

Every container in this module answers a slightly different question about data and set answers the simplest one of all: does this value already exist.

---

## 20. Key Takeaways

- **std::set** stores unique values kept automatically sorted using a balanced tree internally.
- **std::unordered_set** stores the same kind of unique values using a hash table with no ordering guarantee but typically faster lookups.
- Inserting a value that already exists in either container is silently ignored rather than creating a duplicate.
- Neither set nor unordered_set supports square bracket access since there is no separate value beyond membership itself.
- A set is a genuinely convenient tool for deduplicating a collection of values in one simple construction step.
