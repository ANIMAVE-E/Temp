# Introduction to Hash Tables

> Understand what hash tables are, how key-value pairs work, and why lookups are fast

Source: https://algorithmxlr8.io/dsa-topic/hash-table-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/hash-table-introduction-f674ce6fbd890ca01f84.mp4)

[![Video lesson](images/hash-table-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/hash-table-introduction-f674ce6fbd890ca01f84.mp4)

## Introduction

A **hash table** stores data as **key → value** pairs. You put a value in with a key, and later you get it back with the same key in about one step.

Think of the coat check at a restaurant. You hand in your jacket and get a ticket with a hook number on it. When you come back the attendant walks straight to that hook. Nobody searches through every coat.

Hash tables are the most used data structure in coding interviews. Counting, finding duplicates, Two Sum and grouping all become fast with one. Every language has one built in: `unordered_map` in C++, `HashMap` in Java, `dict` in Python, `Dictionary` in C# and `map` in Go.

By the end you will be able to build a small hash table by hand and in code, and you will know when to reach for one.

![The key Alice goes through a hash function, gives index 2 and lands in slot 2 with value 95](images/hash-table-introduction/01-overview-b6c69bfe.png)

*The hash function turns the key Alice into index 2, and the value sits in slot 2.*

## 1. The Problem It Solves

Say you keep the test scores of a class: Alice 95, Bob 82 and Carol 78. You want to look up a score by the student's name many times a day.

### The Naive Way

The simplest idea is a list of (name, score) pairs. To find a score you check the names one by one from the start.

![A list of three pairs where Alice and Bob are checked and Carol is found at index 2](images/hash-table-introduction/02-linear-scan-ed9b3a52.png)

*Finding Carol in a plain list takes 3 checks.*

Finding Carol takes 3 checks. Finding Dave also takes 3 checks, and only then do we learn that he is not there. With n students one lookup costs up to n checks, which is **O(n)**.

### Why the Naive Way Is Slow

If a school has 100,000 students and we answer 100,000 lookups, that is up to 10 billion name checks.

A sorted list with binary search brings one lookup down to O(log n). But every insert must then shift elements to keep the order, and that costs O(n).

We want insert, lookup and delete to take about one step each. A hash table gives exactly that on average.

## 2. The Core Idea

An array already finds a cell in one step if you know its index. `arr[5]` jumps straight to cell 5 without looking at cells 0 to 4.

So the trick is to turn the key into an index. A **hash function** takes a key such as "Carol" and returns a whole number. We take that number modulo the array size to get a position in the array.

Each position of that array is called a **slot** or **bucket**. The modulo operator `%` gives the remainder of a division, so `497 % 7` is 0 and the result always fits inside the array.

![Finding Carol: a list checks three names in O(n) while a hash table computes 497 % 7 = 0 and jumps to slot 0 in O(1)](images/hash-table-introduction/03-core-idea-979a086d.png)

*A list checks names one by one. A hash table computes the slot and jumps there.*

> 💡 **index = hash(key) % size.** Compute where the key lives and go there directly instead of searching.

Why does this always find the right slot? A hash function is **deterministic**, which means the same key always gives the same number. So storing Carol and looking up Carol both land on slot 0.

The work no longer depends on how many keys are stored. It depends only on computing the hash and reading one slot.

## 3. Hash Functions

A hash function is any rule that turns a key into a whole number. In this doc we use a simple one so that you can check every number by hand.

- Add up the **character codes** of the key. Every character has a number. For example A is 65 and l is 108.
- Take that total modulo 7, because our table has 7 slots. The result is always between 0 and 6.

![Alice: 65 + 108 + 105 + 99 + 101 = 478, and 478 % 7 gives slot 2](images/hash-table-introduction/04-hash-alice-e380ac7d.png)

*Alice adds up to 478, and 478 % 7 = 2.*

For Alice the codes add up to 478. Since 478 = 7 × 68 + 2, the remainder is 2 and Alice goes to slot 2. Here are all the keys we will use.

| Key | Character codes | Sum | Sum % 7 |
|---|---|---|---|
| Alice | 65 + 108 + 105 + 99 + 101 | 478 | 2 |
| Bob | 66 + 111 + 98 | 275 | 2 |
| Carol | 67 + 97 + 114 + 111 + 108 | 497 | 0 |
| Dave | 68 + 97 + 118 + 101 | 384 | 6 |

### What Makes a Good Hash Function

- **Deterministic**: the same key always gives the same number.
- **Fast**: it reads the key once and does a little maths per character.
- **Spreads keys evenly**: different keys should land on different slots as often as possible.

> **Note:** Our sum of codes is easy to follow but weak. The words "listen" and "silent" have the same letters, so they always get the same slot. Real libraries mix the characters much more. Java multiplies the running hash by 31 before adding each character.

## 4. Collisions

Look at the table again. Alice and Bob both land on slot 2. When two different keys get the same slot it is called a **collision**.

![Alice gives 478 % 7 = 2 and Bob gives 275 % 7 = 2, so both point to slot 2](images/hash-table-introduction/05-collision-a0c3e4a7.png)

*Alice and Bob both hash to slot 2.*

Collisions cannot be avoided. There are endless possible names but only 7 slots, so some names must share a slot. Every hash table needs a plan for them.

### Separate Chaining

In **separate chaining** each slot holds a small list called a **chain**. Every key that lands on that slot is added to its chain.

![Slot 0 holds Carol: 78, slot 2 holds a chain Alice: 95 then Bob: 82, and the other slots are empty](images/hash-table-introduction/06-chaining-bae3888f.png)

*After three inserts slot 2 holds a chain of Alice and Bob.*

To find Bob we go to slot 2 and walk its chain. We compare keys until one matches. When keys are spread well the chains stay short, so the walk still takes about one step on average.

> 💡 The hash only picks the slot. Inside the slot we still compare the real keys, because two keys can share a slot.

### Open Addressing

**Open addressing** keeps one entry per slot. On a collision it tries other slots in a fixed order until it finds a free one. The simplest order is **linear probing**, which tries the next slot each time.

![Bob wants slot 2 but it is taken. Slot 3 is free and Bob is stored there](images/hash-table-introduction/07-probing-a27c4b11.png)

*With linear probing Bob moves to the next free slot, slot 3.*

A lookup for Bob then starts at slot 2, sees Alice, moves to slot 3 and finds Bob. Python's `dict` uses open addressing. Java's `HashMap` and C++'s `unordered_map` use chaining.

The rest of this doc uses chaining.

## 5. Load Factor and Resizing

The **load factor** tells you how full the table is. It is the number of stored keys divided by the number of slots.

Our table holds 3 keys in 7 slots, so its load factor is 3 / 7 ≈ 0.43. As the load factor grows the chains get longer and lookups slow down.

So real hash tables **resize**. When the load factor passes a limit they make a bigger array, usually twice the size, and **rehash** every key.

Rehash means computing each key's slot again for the new size. `% 7` and `% 14` give different slots, so every key has to move.

![7 slots with 6 keys has load about 0.86, grows to 14 slots, and after rehashing the load is about 0.43](images/hash-table-introduction/08-resize-f404ab9e.png)

*With 6 keys in 7 slots the table is too full, so it grows to 14 slots and rehashes.*

With 6 keys in 7 slots the load factor is 6 / 7 ≈ 0.86. After growing to 14 slots it is 6 / 14 ≈ 0.43.

| Language | Built-in map | Grows when |
|---|---|---|
| Java | `HashMap` | load factor passes 0.75 (starts with 16 slots) |
| C++ | `unordered_map` | load factor would pass 1.0 |
| Python | `dict` | about two thirds full |

> **Note:** One resize costs O(n) because every key moves. It only happens after the table has doubled, so averaged over all inserts each insert is still O(1). This is called **amortised** O(1).

## 6. Step by Step Example

Let us build our 7 slot table by hand with the same hash. We run exactly the operations that the code in the next section runs.

### Insert Three Scores

Alice hashes to slot 2. Slot 2 is empty, so Alice: 95 starts its chain.

Bob also hashes to slot 2. The chain already has Alice, which is a different key. So Bob: 82 is added to the end of the chain.

Carol hashes to slot 0. Slot 0 is empty, so Carol: 78 goes there.

![Slot 0 holds Carol: 78, slot 2 holds a chain Alice: 95 then Bob: 82, and the other slots are empty](images/hash-table-introduction/06-chaining-bae3888f.png)

*The table after three inserts. Slot 2 has a chain of two.*

### Look Up Alice

Alice hashes to slot 2. The first entry in the chain is Alice, so `get("Alice")` returns **95** after one comparison.

### Check Bob

Bob hashes to slot 2. The first entry is Alice, which is not Bob. The second entry is Bob, so `contains("Bob")` returns **true** after two comparisons.

![Slot 2 chain: Alice: 95 is checked and is not Bob, then Bob: 82 matches](images/hash-table-introduction/09-find-bob-dd6f6a95.png)

*Checking Bob walks past Alice and matches on the second entry.*

### Check Dave

Dave hashes to 384 % 7 = 6. Slot 6 is empty, so Dave cannot be in the table. `contains("Dave")` returns **false** without comparing a single key.

![Dave hashes to slot 6, slot 6 is empty, so the result is not found](images/hash-table-introduction/10-find-dave-633fdb48.png)

*Dave hashes to an empty slot, so he is not in the table.*

### Delete Bob

Bob hashes to slot 2. We walk the chain, find Bob and unlink his entry. Alice stays where she was and now ends the chain.

`remove("Bob")` returns true. A later `get("Bob")` compares only Alice and returns -1, because Bob is gone.

![Slot 2 now points to Alice: 95 and then null, and Bob: 82 is unlinked and deleted](images/hash-table-introduction/11-delete-bob-e7eb3928.png)

*Deleting Bob unlinks his entry. Alice now ends the chain in slot 2.*

| Step | Operation | Slot | Compares | Result | Slot 2 chain after |
|---|---|---|---|---|---|
| 1 | put Alice 95 | 2 | 0 | added | Alice |
| 2 | put Bob 82 | 2 | 1 | added at end | Alice → Bob |
| 3 | put Carol 78 | 0 | 0 | added | Alice → Bob |
| 4 | get Alice | 2 | 1 | 95 | Alice → Bob |
| 5 | contains Bob | 2 | 2 | true | Alice → Bob |
| 6 | contains Dave | 6 | 0 | false | Alice → Bob |
| 7 | remove Bob | 2 | 2 | true | Alice |
| 8 | get Bob | 2 | 1 | -1 | Alice |

Every operation looked at one slot and at most two entries. That is why a hash table is fast.

## 7. Code Implementation

`HashTable` is a chained hash table with 7 slots and the same sum of codes hash. `put` adds a key or updates its value. `get` returns the value or -1 when the key is missing. `contains` says whether a key exists and `remove` deletes it.

The program first prints the slot of each key and then runs the dry run above. C# uses PascalCase names and Python uses `index_for` in snake_case.

**cpp**

```cpp
#include <iostream>
#include <list>
#include <string>
#include <utility>
#include <vector>
using namespace std;

class HashTable {
    static const int SIZE = 7;
    vector<list<pair<string, int>>> buckets;

public:
    HashTable() : buckets(SIZE) {}

    int indexFor(const string& key) const {
        int total = 0;
        for (char ch : key) {
            total += ch;
        }
        return total % SIZE;
    }

    void put(const string& key, int value) {
        list<pair<string, int>>& bucket = buckets[indexFor(key)];
        for (pair<string, int>& entry : bucket) {
            if (entry.first == key) {
                entry.second = value;
                return;
            }
        }
        bucket.push_back({key, value});
    }

    int get(const string& key) const {
        for (const pair<string, int>& entry : buckets[indexFor(key)]) {
            if (entry.first == key) {
                return entry.second;
            }
        }
        return -1;
    }

    bool contains(const string& key) const {
        for (const pair<string, int>& entry : buckets[indexFor(key)]) {
            if (entry.first == key) {
                return true;
            }
        }
        return false;
    }

    bool remove(const string& key) {
        list<pair<string, int>>& bucket = buckets[indexFor(key)];
        for (auto it = bucket.begin(); it != bucket.end(); ++it) {
            if (it->first == key) {
                bucket.erase(it);
                return true;
            }
        }
        return false;
    }
};

int main() {
    HashTable scores;
    scores.put("Alice", 95);
    scores.put("Bob", 82);
    scores.put("Carol", 78);

    for (const string& name : {"Alice", "Bob", "Carol", "Dave"}) {
        cout << name << " -> slot " << scores.indexFor(name) << endl;
    }

    cout << boolalpha;
    cout << scores.get("Alice") << endl;
    cout << scores.contains("Bob") << endl;
    cout << scores.contains("Dave") << endl;
    cout << scores.remove("Bob") << endl;
    cout << scores.get("Bob") << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        HashTable scores = new HashTable();
        scores.put("Alice", 95);
        scores.put("Bob", 82);
        scores.put("Carol", 78);

        for (String name : new String[] {"Alice", "Bob", "Carol", "Dave"}) {
            System.out.println(name + " -> slot " + scores.indexFor(name));
        }

        System.out.println(scores.get("Alice"));
        System.out.println(scores.contains("Bob"));
        System.out.println(scores.contains("Dave"));
        System.out.println(scores.remove("Bob"));
        System.out.println(scores.get("Bob"));
    }
}

class HashTable {
    private static final int SIZE = 7;

    private static class Entry {
        String key;
        int value;

        Entry(String key, int value) {
            this.key = key;
            this.value = value;
        }
    }

    private final List<LinkedList<Entry>> buckets = new ArrayList<>();

    HashTable() {
        for (int i = 0; i < SIZE; i++) {
            buckets.add(new LinkedList<>());
        }
    }

    int indexFor(String key) {
        int total = 0;
        for (char ch : key.toCharArray()) {
            total += ch;
        }
        return total % SIZE;
    }

    void put(String key, int value) {
        LinkedList<Entry> bucket = buckets.get(indexFor(key));
        for (Entry entry : bucket) {
            if (entry.key.equals(key)) {
                entry.value = value;
                return;
            }
        }
        bucket.add(new Entry(key, value));
    }

    int get(String key) {
        for (Entry entry : buckets.get(indexFor(key))) {
            if (entry.key.equals(key)) {
                return entry.value;
            }
        }
        return -1;
    }

    boolean contains(String key) {
        for (Entry entry : buckets.get(indexFor(key))) {
            if (entry.key.equals(key)) {
                return true;
            }
        }
        return false;
    }

    boolean remove(String key) {
        Iterator<Entry> it = buckets.get(indexFor(key)).iterator();
        while (it.hasNext()) {
            if (it.next().key.equals(key)) {
                it.remove();
                return true;
            }
        }
        return false;
    }
}

```

**python**

```python
class HashTable:
    SIZE = 7

    def __init__(self):
        self.buckets = [[] for _ in range(self.SIZE)]

    def index_for(self, key):
        total = 0
        for ch in key:
            total += ord(ch)
        return total % self.SIZE

    def put(self, key, value):
        bucket = self.buckets[self.index_for(key)]
        for entry in bucket:
            if entry[0] == key:
                entry[1] = value
                return
        bucket.append([key, value])

    def get(self, key):
        for entry in self.buckets[self.index_for(key)]:
            if entry[0] == key:
                return entry[1]
        return -1

    def contains(self, key):
        for entry in self.buckets[self.index_for(key)]:
            if entry[0] == key:
                return True
        return False

    def remove(self, key):
        bucket = self.buckets[self.index_for(key)]
        for i, entry in enumerate(bucket):
            if entry[0] == key:
                bucket.pop(i)
                return True
        return False


if __name__ == "__main__":
    scores = HashTable()
    scores.put("Alice", 95)
    scores.put("Bob", 82)
    scores.put("Carol", 78)

    for name in ["Alice", "Bob", "Carol", "Dave"]:
        print(name, "-> slot", scores.index_for(name))

    print(scores.get("Alice"))
    print(scores.contains("Bob"))
    print(scores.contains("Dave"))
    print(scores.remove("Bob"))
    print(scores.get("Bob"))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class HashTable
{
    private const int Size = 7;

    private class Entry
    {
        public string Key;
        public int Value;

        public Entry(string key, int value)
        {
            Key = key;
            Value = value;
        }
    }

    private readonly List<Entry>[] buckets = new List<Entry>[Size];

    public HashTable()
    {
        for (int i = 0; i < Size; i++)
        {
            buckets[i] = new List<Entry>();
        }
    }

    public int IndexFor(string key)
    {
        int total = 0;
        foreach (char ch in key)
        {
            total += ch;
        }
        return total % Size;
    }

    public void Put(string key, int value)
    {
        List<Entry> bucket = buckets[IndexFor(key)];
        foreach (Entry entry in bucket)
        {
            if (entry.Key == key)
            {
                entry.Value = value;
                return;
            }
        }
        bucket.Add(new Entry(key, value));
    }

    public int Get(string key)
    {
        foreach (Entry entry in buckets[IndexFor(key)])
        {
            if (entry.Key == key)
            {
                return entry.Value;
            }
        }
        return -1;
    }

    public bool Contains(string key)
    {
        foreach (Entry entry in buckets[IndexFor(key)])
        {
            if (entry.Key == key)
            {
                return true;
            }
        }
        return false;
    }

    public bool Remove(string key)
    {
        List<Entry> bucket = buckets[IndexFor(key)];
        for (int i = 0; i < bucket.Count; i++)
        {
            if (bucket[i].Key == key)
            {
                bucket.RemoveAt(i);
                return true;
            }
        }
        return false;
    }
}

class Program
{
    static void Main()
    {
        HashTable scores = new HashTable();
        scores.Put("Alice", 95);
        scores.Put("Bob", 82);
        scores.Put("Carol", 78);

        foreach (string name in new[] { "Alice", "Bob", "Carol", "Dave" })
        {
            Console.WriteLine(name + " -> slot " + scores.IndexFor(name));
        }

        Console.WriteLine(scores.Get("Alice"));
        Console.WriteLine(scores.Contains("Bob"));
        Console.WriteLine(scores.Contains("Dave"));
        Console.WriteLine(scores.Remove("Bob"));
        Console.WriteLine(scores.Get("Bob"));
    }
}
```

**go**

```go
package main

import "fmt"

const size = 7

type entry struct {
	key   string
	value int
}

type HashTable struct {
	buckets [][]entry
}

func newHashTable() *HashTable {
	return &HashTable{buckets: make([][]entry, size)}
}

func (h *HashTable) indexFor(key string) int {
	total := 0
	for i := 0; i < len(key); i++ {
		total += int(key[i])
	}
	return total % size
}

func (h *HashTable) put(key string, value int) {
	idx := h.indexFor(key)
	for i := range h.buckets[idx] {
		if h.buckets[idx][i].key == key {
			h.buckets[idx][i].value = value
			return
		}
	}
	h.buckets[idx] = append(h.buckets[idx], entry{key, value})
}

func (h *HashTable) get(key string) int {
	for _, e := range h.buckets[h.indexFor(key)] {
		if e.key == key {
			return e.value
		}
	}
	return -1
}

func (h *HashTable) contains(key string) bool {
	for _, e := range h.buckets[h.indexFor(key)] {
		if e.key == key {
			return true
		}
	}
	return false
}

func (h *HashTable) remove(key string) bool {
	idx := h.indexFor(key)
	bucket := h.buckets[idx]
	for i, e := range bucket {
		if e.key == key {
			h.buckets[idx] = append(bucket[:i], bucket[i+1:]...)
			return true
		}
	}
	return false
}

func main() {
	scores := newHashTable()
	scores.put("Alice", 95)
	scores.put("Bob", 82)
	scores.put("Carol", 78)

	for _, name := range []string{"Alice", "Bob", "Carol", "Dave"} {
		fmt.Println(name, "-> slot", scores.indexFor(name))
	}

	fmt.Println(scores.get("Alice"))
	fmt.Println(scores.contains("Bob"))
	fmt.Println(scores.contains("Dave"))
	fmt.Println(scores.remove("Bob"))
	fmt.Println(scores.get("Bob"))
}
```

- `indexFor` adds the character codes into `total` and returns `total % SIZE`. The name is `total` and not `sum` because `sum` is a built-in function in Python.
- Each bucket is a list of entries. An entry keeps the key as well as the value, because we need the key to tell apart keys that share a slot.
- `put` walks the chain first. If the key is already there it only updates the value, so a key is never stored twice.
- `get` and `contains` walk only one chain and never the whole table.
- `remove` unlinks the matching entry and returns true. It returns false when the key is missing.
- Returning -1 for a missing key works here because scores are never negative. Built-in maps use null or a second result instead.

The program prints the slots 2, 2, 0 and 6 that we found by hand. Then it prints 95 for Alice and true for Bob. After that it prints false for Dave, true for the delete and -1 for Bob. Python and C# write True and False with a capital letter.

## 8. Built In Hash Maps

In interviews and real projects you use the hash map your language already has. It does the hashing, collision handling and resizing for you.

| Language | Insert | Lookup | Exists | Delete |
|---|---|---|---|---|
| C++ `unordered_map` | `m[k] = v` | `m.at(k)` | `m.count(k)` | `m.erase(k)` |
| Java `HashMap` | `put(k, v)` | `get(k)` | `containsKey(k)` | `remove(k)` |
| Python `dict` | `d[k] = v` | `d[k]` or `d.get(k)` | `k in d` | `del d[k]` |
| C# `Dictionary` | `d[k] = v` | `d[k]` or `TryGetValue` | `ContainsKey(k)` | `Remove(k)` |
| Go `map` | `m[k] = v` | `m[k]` | `v, ok := m[k]` | `delete(m, k)` |

This program does the same work with the built-in map. It inserts three scores and reads Alice. Then it checks Bob and Dave, deletes Bob and prints the pairs that are left.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
using namespace std;

int main() {
    unordered_map<string, int> scores;

    scores["Alice"] = 95;
    scores["Bob"] = 82;
    scores["Carol"] = 78;

    cout << scores["Alice"] << endl;

    cout << boolalpha;
    cout << (scores.find("Bob") != scores.end()) << endl;
    cout << (scores.find("Dave") != scores.end()) << endl;

    scores.erase("Bob");

    for (const auto& entry : scores) {
        cout << entry.first << ": " << entry.second << endl;
    }
    return 0;
}
```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Map<String, Integer> scores = new HashMap<>();

        scores.put("Alice", 95);
        scores.put("Bob", 82);
        scores.put("Carol", 78);

        System.out.println(scores.get("Alice"));

        System.out.println(scores.containsKey("Bob"));
        System.out.println(scores.containsKey("Dave"));

        scores.remove("Bob");

        for (Map.Entry<String, Integer> entry : scores.entrySet()) {
            System.out.println(entry.getKey() + ": " + entry.getValue());
        }
    }
}
```

**python**

```python
if __name__ == "__main__":
    scores = {}

    scores["Alice"] = 95
    scores["Bob"] = 82
    scores["Carol"] = 78

    print(scores["Alice"])

    print("Bob" in scores)
    print("Dave" in scores)

    del scores["Bob"]

    for key, value in scores.items():
        print(f"{key}: {value}")
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> scores = new Dictionary<string, int>();

        scores["Alice"] = 95;
        scores["Bob"] = 82;
        scores["Carol"] = 78;

        Console.WriteLine(scores["Alice"]);

        Console.WriteLine(scores.ContainsKey("Bob"));
        Console.WriteLine(scores.ContainsKey("Dave"));

        scores.Remove("Bob");

        foreach (KeyValuePair<string, int> entry in scores)
        {
            Console.WriteLine(entry.Key + ": " + entry.Value);
        }
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	scores := map[string]int{}

	scores["Alice"] = 95
	scores["Bob"] = 82
	scores["Carol"] = 78

	fmt.Println(scores["Alice"])

	_, hasBob := scores["Bob"]
	_, hasDave := scores["Dave"]
	fmt.Println(hasBob)
	fmt.Println(hasDave)

	delete(scores, "Bob")

	for key, value := range scores {
		fmt.Printf("%s: %d\n", key, value)
	}
}
```

- Every version prints 95, then true for Bob and false for Dave.
- The last two lines are Alice: 95 and Carol: 78. Their order is not promised in C++ or Java. C# and Go do not promise it either, because these maps do not keep insertion order.
- Python's `dict` keeps insertion order since Python 3.7. So it always prints Alice before Carol.
- In C++ `scores["Dave"]` on a missing key inserts Dave with the value 0. Use `find` or `count` when you only want to check.
- In Go a missing key reads as 0. The second result, `hasBob` here, tells you whether the key was really there.

> **Note:** Need the keys in insertion order? Use `LinkedHashMap` in Java. Need them sorted? Use `TreeMap` in Java, `std::map` in C++ or `SortedDictionary` in C#. These cost O(log n) per operation.

## 9. Time and Space Complexity

With a decent hash function and resizing the chains stay short. So each operation hashes the key and looks at a few entries.

| Operation | Average | Worst | Extra space | Why |
|---|---|---|---|---|
| Insert | O(1) | O(n) | O(1) | Hash the key and scan one short chain |
| Lookup | O(1) | O(n) | O(1) | Only one chain is searched |
| Contains | O(1) | O(n) | O(1) | Same work as lookup |
| Delete | O(1) | O(n) | O(1) | Find the entry in one chain and unlink it |
| Resize | O(n) | O(n) | O(n) | Every key is rehashed into a new array |

The worst case happens when many keys land in the same slot. Then one chain holds almost all n keys and every operation walks it. That is O(n).

Java 8 and later turns a long chain of about 8 entries into a balanced tree once the table has at least 64 slots. This makes its worst case O(log n) per operation.

Hashing a string reads every character, so it really costs O(L) for a key of length L. We call it O(1) because keys are usually short.

The whole table needs O(n + m) space for n entries and m slots. Since resizing keeps m close to n, this is O(n).

## 10. Common Mistakes

These are the bugs beginners hit most often with hash tables.

- **Reading a missing key the wrong way.** In C++ `m[k]` silently inserts k with 0. In Python `d[k]` raises KeyError. Fix: check with `find` or `in` first, or use `get` with a default.
- **Comparing only the hash.** Two keys can share a slot, just like Alice and Bob. Fix: always compare the real keys inside the bucket.
- **Expecting a fixed order.** Java `HashMap` and C++ `unordered_map` can give keys in any order, and Go even shuffles it on purpose. Fix: sort the keys first or use an ordered map.
- **Changing a key after inserting it.** Its hash changes too, so the table looks in the wrong slot and never finds it. Fix: use keys that cannot change, such as strings, numbers and tuples. That is why a Python list cannot be a key.
- **Forgetting the O(n) worst case.** On Codeforces some tests are built so that many keys collide in `unordered_map` and the solution times out. Fix: use a custom hash with a random seed, or use `map` instead.
- **Saying a hash table uses no extra space.** It stores every key and value plus empty slots. Fix: count it as O(n) space when you analyse a solution.

## 11. When To Use It

Look for these signals in the problem statement.

- You must find, add or remove items by a key again and again.
- The question asks whether you have **seen** something before, such as a duplicate.
- You must **count** how often each value appears.
- You must **group** items that share something, like words that are anagrams.
- You need a fast **complement** check, like looking for target − x in Two Sum.

![Decision chart: if you find, count or group items by a key and do not need sorted order use a hash table, if you need sorted order use TreeMap or std::map](images/hash-table-introduction/12-when-to-use-ed67985a.png)

*Use a hash table when you look things up by key and do not need sorted order.*

### Three Common Patterns

- **Frequency count**: the map stores value → count.
- **Seen before**: store each number as you go and check its complement. This turns Two Sum from O(n²) into O(n).
- **Grouping**: the key is a category and the value is a list of the items in it.

### Classic Problems

- Two Sum, LeetCode 1 (seen before)
- Contains Duplicate, LeetCode 217 (seen before)
- Valid Anagram, LeetCode 242 (frequency count)
- Group Anagrams, LeetCode 49 (grouping)
- Subarray Sum Equals K, LeetCode 560 (prefix sums stored in a map)

## 12. Key Takeaways

- A hash table stores key → value pairs in an array and finds the slot with index = hash(key) % size.
- The hash function is deterministic. So insert and lookup for the same key always reach the same slot.
- Different keys can share a slot. Chaining keeps a list in each slot, while open addressing probes for another free slot.
- The load factor is keys divided by slots. Tables resize and rehash when it gets too high, so chains stay short.
- Insert, lookup and delete are O(1) on average and O(n) in the worst case. The table uses O(n) space.
- Reach for a hash table to count, group, spot duplicates or check a complement. Use a tree map when you need sorted keys.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Design HashMap](https://leetcode.com/problems/design-hashmap/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/design-hashmap.md) |
| 2 | [Maximum Number of Balloons](https://leetcode.com/problems/maximum-number-of-balloons/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/maximum-number-of-balloons.md) |
| 3 | [Number of Good Pairs](https://leetcode.com/problems/number-of-good-pairs/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Fenwick%20Tree%20Binary%20Indexed%20Tree/number-of-good-pairs.md) |
| 4 | [Isomorphic Strings](https://leetcode.com/problems/isomorphic-strings/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/isomorphic-strings.md) |
| 5 | [Ransom Note](https://leetcode.com/problems/ransom-note/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/ransom-note.md) |
| 6 | [Contains Duplicate II](https://leetcode.com/problems/contains-duplicate-ii/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/contains-duplicate-ii.md) |
| 7 | [Group Anagrams](https://leetcode.com/problems/group-anagrams/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/group-anagrams.md) |
| 8 | [Encode and Decode TinyURL](https://leetcode.com/problems/encode-and-decode-tinyurl/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/encode-and-decode-tinyurl.md) |
| 9 | [Reorganize String](https://leetcode.com/problems/reorganize-string/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/reorganize-string.md) |
| 10 | [Longest Consecutive Sequence](https://leetcode.com/problems/longest-consecutive-sequence/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/longest-consecutive-sequence.md) |
| 11 | [Split Array into Consecutive Subsequences](https://leetcode.com/problems/split-array-into-consecutive-subsequences/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/split-array-into-consecutive-subsequences.md) |
| 12 | [Number of Matching Subsequences](https://leetcode.com/problems/number-of-matching-subsequences/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/number-of-matching-subsequences.md) |
| 13 | [Number of Good Ways to Split a String](https://leetcode.com/problems/number-of-good-ways-to-split-a-string/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/number-of-good-ways-to-split-a-string.md) |
