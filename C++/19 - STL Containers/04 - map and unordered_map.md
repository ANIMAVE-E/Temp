# map and unordered_map

*C++ › STL Containers*

Source: https://algorithmxlr8.io/languages/cpp/module-19-stl-containers/cpp-map-and-unordered-map

Every container covered so far accesses elements by position such as an index or a link to the next node. **std::map** and **std::unordered_map** instead access elements by a meaningful key storing key value pairs exactly the way Module 18's KeyValue class template preview already hinted at.

---

## 1. What a map Actually Stores

A std::map with a key type and a value type stores a collection of key value pairs where each key is unique and maps to exactly one value. Looking up a value by its key is the core operation a map is built around replacing what would otherwise need a manual search through a vector of pairs by hand.

![A map of string keys to int values holding three entries: age mapping to 30 and score mapping to 95 and level mapping to 3](images/cpp-map-and-unordered-map/1789105811610-834594593.png)

*A map stores key value pairs and lets a value be looked up directly by its key rather than by position.*

```cpp
#include <map>

std::map<std::string, int> scores;
scores["Amit"] = 90;
scores["Priya"] = 85;
std::cout << scores["Amit"] << std::endl; // 90
```

---

## 2. Inserting and Accessing With Square Brackets

The square bracket operator on a map behaves quite differently from a vector's. scores["Amit"] = 90 either updates an existing entry for that key or creates a brand new one if that key did not already exist. This behavior is worth being deliberate about since it means a simple typo in a key name silently creates a new entry rather than raising any error.

> **A subtle trap worth knowing**
>
> Simply reading scores["Charlie"] when Charlie was never actually inserted creates a new entry for Charlie with a default constructed value rather than signaling that the key was missing. find() covered next is the safer way to check for a key's existence without accidentally creating one.

---

## 3. Checking Whether a Key Exists With find

find() returns an iterator pointing at the matching entry if the key exists or an iterator equal to end() if it does not. This lets a key's existence be checked safely without the accidental insertion risk the square bracket operator carries.

```cpp
std::map<std::string, int> scores = {{"Amit", 90}};

auto it = scores.find("Amit");
if (it != scores.end()) {
    std::cout << "Found: " << it->second << std::endl; // Found: 90
} else {
    std::cout << "Not found" << std::endl;
}
```

---

## 4. A map Keeps Its Keys Sorted

std::map keeps its entries sorted by key at all times and is internally implemented as a balanced binary search tree. Iterating over a map with a range based for loop always visits entries in sorted key order automatically without any explicit sort call needed.

```cpp
std::map<std::string, int> scores = {{"Priya", 85}, {"Amit", 90}, {"Zara", 78}};

for (auto& entry : scores) { // visits Amit then Priya then Zara, alphabetical order
    std::cout << entry.first << ": " << entry.second << std::endl;
}
```

---

## 5. std::unordered_map: Faster but Unsorted

std::unordered_map stores the exact same kind of key value pairs but uses a hash table internally instead of a sorted tree. Looking up a key is typically faster on an unordered_map than on a map but iterating over it visits entries in no particular guaranteed order at all.

```cpp
#include <unordered_map>

std::unordered_map<std::string, int> scores;
scores["Amit"] = 90;
scores["Priya"] = 85;
// iterating here visits entries in some unspecified order, not alphabetical
```

| Container | Order | Typical lookup speed |
|---|---|---|
| map | Always sorted by key | Slower, logarithmic time |
| unordered_map | No guaranteed order | Faster, close to constant time on average |

---

## 6. Choosing Between map and unordered_map

unordered_map is the better default whenever sorted order does not actually matter since its lookups are typically faster. map earns its place specifically when entries genuinely need to be visited in sorted key order or when a key type does not support hashing well but does support ordering through <.

---

## 7. Removing an Entry

erase() removes an entry by its key from either container. It does nothing at all and does not throw any error if that key was never present in the first place.

```cpp
std::map<std::string, int> scores = {{"Amit", 90}};
scores.erase("Amit");
std::cout << scores.size() << std::endl; // 0
```

---

## 8. A Second Worked Example: Counting Word Frequency

A classic word frequency counter shows a map used for exactly the job it is built for tallying how many times each distinct word appears across a piece of text and using the key's natural sorted order to print results alphabetically for free.

```cpp
std::map<std::string, int> wordCount;
std::vector<std::string> words = {"cat", "dog", "cat", "bird", "dog", "cat"};

for (const std::string& word : words) {
    wordCount[word]++;
}

for (auto& entry : wordCount) {
    std::cout << entry.first << ": " << entry.second << std::endl;
}
// bird: 1, cat: 3, dog: 2, printed in alphabetical order automatically
```

---

## 9. A Third Worked Example: A Fast Lookup Cache

A simple in memory cache using unordered_map shows the container chosen specifically for its raw lookup speed where sorted order genuinely does not matter at all and only how quickly a cached value can be found by its key does.

```cpp
#include <unordered_map>

class Cache {
public:
    void store(std::string key, std::string value) { data[key] = value; }
    bool has(std::string key) { return data.find(key) != data.end(); }

private:
    std::unordered_map<std::string, std::string> data;
};
```

---

## 10. Common Mistakes with map and unordered_map

- Reading a key with square brackets purely to check existence which silently inserts a new default entry as a side effect.
- Reaching for map by default when unordered_map would offer faster lookups since sorted order was never actually needed.
- Assuming unordered_map iterates in insertion order or any other predictable order at all when no such guarantee exists.
- Using a key type that does not support hashing well with unordered_map without understanding the performance consequences.

---

## 11. A Fourth Worked Example: Grouping Data by a Key

A map from a category name to a vector of items shows two containers from this module combining naturally, using map's lookup strength to organize related groups of data that each need their own growable list underneath.

```cpp
std::map<std::string, std::vector<std::string>> groups;
groups["fruit"].push_back("apple");
groups["fruit"].push_back("banana");
groups["vegetable"].push_back("carrot");

for (auto& group : groups) {
    std::cout << group.first << ": " << group.second.size() << " items" << std::endl;
}
```

---

## 12. count() as a Quick Existence Check

count() returns 1 if a key exists in a map or unordered_map and 0 if it does not since keys are always unique. Some codebases prefer it over find() for a plain existence check purely because it reads slightly more directly even though both accomplish the same safe check.

```cpp
std::map<std::string, int> scores = {{"Amit", 90}};
if (scores.count("Amit")) {
    std::cout << "Amit has a score" << std::endl;
}
```

---

## 13. A Fifth Worked Example: A Phone Book Lookup

A small phone book example ties every piece of this topic together at once, inserting entries checking existence safely and removing an entry that is no longer needed.

```cpp
std::unordered_map<std::string, std::string> phoneBook;
phoneBook["Amit"] = "555-0101";
phoneBook["Priya"] = "555-0102";

if (phoneBook.count("Amit")) {
    std::cout << phoneBook["Amit"] << std::endl;
}

phoneBook.erase("Priya");
std::cout << phoneBook.size() << std::endl; // 1
```

---

## 14. Common Mistakes Revisited With Concrete Fixes

- Reading scores["Charlie"] purely to check if Charlie exists which silently creates a new zero valued entry when the fix is always using find or count instead.
- Choosing map when a program never actually relies on sorted iteration order where unordered_map would have been the faster choice.

---

## 15. A Quick Reference for This Topic

| Function | What it does |
|---|---|
| [] | Reads or writes a value, inserts a default entry if the key is missing |
| find() | Safely checks for a key without inserting anything |
| count() | Returns 1 or 0 depending on whether the key exists |
| erase() | Removes an entry by key, safe even if the key was never present |

---

## 16. One Sentence Summary Worth Memorizing

Choose map when sorted order genuinely matters and choose unordered_map for everything else where raw lookup speed is the priority.

---

## 17. A Quick Self Check

Before reaching for map out of habit it helps to ask whether anything in the program actually depends on iterating the keys in sorted order since unordered_map is very often the faster choice once that requirement turns out not to exist.

Keeping that one question in mind saves real lookup time across a surprising number of everyday programs.

Both containers close the loop on key based access started by the very first sentence of this topic.

---

## 18. Key Takeaways

- **std::map** stores key value pairs sorted by key using a balanced tree internally.
- **std::unordered_map** stores the same kind of key value pairs but uses a hash table and offers no ordering guarantee.
- Square bracket access on a map inserts a new entry if the key does not already exist while find() checks existence safely instead.
- unordered_map is typically faster for lookups while map guarantees sorted iteration order.
- erase() removes an entry by key from either container safely even if that key was never present.
