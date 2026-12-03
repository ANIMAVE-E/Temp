# Introduction to Randomized Set (Insert Delete GetRandom O(1))

*Data Structure Design › Randomized Set*

> Learn how combining a dynamic array with a value to index hash map achieves O(1) insert, remove, and uniformly random access

Source: https://algorithmxlr8.io/dsa-topic/data-structure-design-randomized-set

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/data-structure-design-randomized-set-3f273f4744b93639b50f.mp4)

[![Video lesson](images/data-structure-design-randomized-set/video-poster.webp)](https://media.algorithmxlr8.io/dsa/data-structure-design-randomized-set-3f273f4744b93639b50f.mp4)

## Introduction

A **Randomized Set** is a data structure that stores distinct values and supports three operations in average O(1) time. It can insert a value and remove a value. It can also return a random stored value, where every value has the same chance.

Think of a raffle box at a school fair. Children drop tickets in. A ticket is taken out when a child goes home. At any moment the host must pull out one ticket, and every ticket must have a fair chance. All three actions must stay instant, even with thousands of tickets.

This is a classic design question in interviews. It is LeetCode 380, Insert Delete GetRandom O(1). It tests a skill that comes up in many design problems: joining two simple structures so that each one covers the weak spot of the other.

By the end you will be able to build this structure yourself and explain why each operation is O(1). We also look at the follow up where the same value can be stored more than once.

![A Randomized Set with the operations insert, remove and getRandom in O(1). It is built from an array of values plus a map from value to index](images/data-structure-design-randomized-set/01-overview-4892459a.png)

*Three operations, each O(1) on average, built from an array and a map.*

## 1. The Problem It Solves

Design a class `RandomizedSet` with three methods.

- `insert(val)`: adds `val` if it is not stored yet. Returns true if it was added and false if it was already there.
- `remove(val)`: removes `val` if it is stored. Returns true if it was removed and false if it was not found.
- `getRandom()`: returns one stored value. Every stored value must have the same chance of being picked. It is only called when the set is not empty.

Every method must run in **average O(1)** time. Average means that over many calls the cost per call stays constant, even if a rare call costs more.

### The Plain Array Way

Keep the values in a **dynamic array**. This is an array that grows as needed, such as `vector` in C++ or `ArrayList` in Java. getRandom is easy here. Pick a random index from 0 to size − 1 and return that cell.

Remove is the problem. The array does not know where a value sits, so it must scan from the left. Then every later element must shift one step left to close the gap.

![Array 1, 2, 3, 4, 5. Removing 2 at index 1 needs 2 reads to find it. Then 3, 4 and 5 each shift one step left](images/data-structure-design-randomized-set/02-array-remove-shift-76da2305.png)

*Removing from the middle costs a scan plus a shift.*

To remove 2 from `[1, 2, 3, 4, 5]` we read 2 cells to find it and move 3 cells to close the gap. With n values each part can take up to n steps, so remove is **O(n)**.

Insert is slow too. Before it appends, it must check that the value is not already stored. That check is the same O(n) scan.

### The Hash Set Way

A **hash set** puts each value in a slot called a **bucket**. A hash function of the value decides which bucket it goes to. Insert, remove and lookup are all O(1) on average.

getRandom is the problem. A hash set has no positions 0, 1, 2 that we can pick from. Picking a random bucket is not fair either, because buckets hold different numbers of values.

![Four buckets. Bucket 1 holds 7 and bucket 2 holds 3, 11 and 19. Buckets 0 and 3 are empty. A random non empty bucket gives 7 a chance of 1/2 and each of 3, 11 and 19 a chance of 1/6](images/data-structure-design-randomized-set/03-hash-buckets-410ddb2a.png)

*A random bucket is unfair: 7 wins half the time instead of 1/4.*

Say 7 sits in bucket 1 and the values 3, 11 and 19 share bucket 2. We skip the empty buckets and pick one of the two full ones. Then 7 comes back with chance 1/2, while 3, 11 and 19 get only 1/2 × 1/3 = 1/6 each. A fair pick would give each of the 4 values 1/4.

The only fair way is to walk through the set and stop at a random position. That walk is O(n).

| Operation | Plain array | Hash set |
|---|---|---|
| insert(val) | O(n) to scan for a copy first | O(1) average |
| remove(val) | O(n) to scan and then shift | O(1) average |
| getRandom() | O(1) with a random index | O(n) to walk to a random spot |

Each structure is fast exactly where the other one is slow. That is the clue for the design.

## 2. The Core Idea

Keep both views of the same values. A dynamic array `vals` holds the values with no gaps. A hash map `idx` stores the index where each value sits in `vals`.

A **hash map** is a hash set that also keeps a second number with each key. Here the key is the value and the stored number is its index.

![vals holds 1, 2 and 3 at indices 0, 1 and 2. The map idx sends 1 to 0, 2 to 1 and 3 to 2](images/data-structure-design-randomized-set/04-core-idea-0665af7d.png)

*The map tells us where each value lives in the array.*

The array gives a fair getRandom in O(1) because we just pick a random index. The map gives the position of any value in O(1), so we never scan.

One problem is still left. Deleting from the middle of the array shifts elements. But a set has no order, so we may fill the hole with the last element and drop the last slot. That costs only O(1).

> 💡 **After every call, `vals[idx[v]] == v` for every stored value v.** To remove a value, move the last value into its hole and fix that index in the map. Then pop the end.

Why is this always correct? Popping the end of a dynamic array never shifts anything. Moving one value changes one index, and we update exactly that one map entry. Nothing else moves, so the rule stays true.

## 3. Insert in O(1)

Insert adds a value only if it is new.

- Look up `val` in `idx`. If it is a key, the value is already stored. Return false and change nothing.
- Append `val` to the end of `vals`.
- Store its index in `idx[val]`. This is the last index, `vals.size() − 1`. Return true.

![vals already holds 1 and 2 at indices 0 and 1, and 3 is appended at index 2](images/data-structure-design-randomized-set/05-insert-b386cd55.png)

*insert(3) appends at index 2 and records idx[3] = 2.*

Take `vals = [1, 2]`. `insert(3)` finds no key 3, so it appends 3 at index 2 and sets `idx[3] = 2`. A later `insert(2)` finds the key 2 and returns false.

Appending is **amortised O(1)**. Now and then the array grows by copying into a bigger block. The size doubles each time, so the copy work averages out to a constant per insert.

## 4. Remove in O(1)

Remove uses the map to find the value and one small trick to avoid shifting. It is often called **swap with last and pop**.

- If `val` is not a key in `idx`, return false.
- `removeIndex = idx[val]`. This cell is the hole we must fill.
- Set `lastIndex = vals.size() − 1` and `lastVal = vals[lastIndex]`.
- Copy the last value into the hole with `vals[removeIndex] = lastVal`. Then fix its index with `idx[lastVal] = removeIndex`.
- Pop the last slot and erase `val` from the map. Return true.

We only copy here instead of doing a full swap, because `val` is thrown away anyway. A real swap works too.

### Remove 2 from the Array

Start with `vals = [1, 2, 3]` and `idx = {1: 0, 2: 1, 3: 2}`. The map says 2 sits at index 1. The last index is 2 and the value there is 3.

![vals 1, 2, 3 where removeIndex 1 points at 2 and lastIndex 2 points at 3](images/data-structure-design-randomized-set/06-remove-find-3e52d3fd.png)

*The map finds 2 at index 1 in O(1), with no scan.*

Copy 3 into index 1 and set `idx[3] = 1`. For a moment 3 appears twice: `vals = [1, 3, 3]`. Then pop the last slot.

![vals 1, 3, 3 after 3 was copied into index 1. The last slot at index 2 is popped](images/data-structure-design-randomized-set/07-remove-move-last-2b7c1b8f.png)

*The last value fills the hole, then the end is popped.*

Finally erase 2 from the map. Now `vals = [1, 3]` and `idx = {1: 0, 3: 1}`. Only one value moved, so the work is O(1).

![vals 1, 3 at indices 0 and 1. idx sends 1 to 0 and 3 to 1, and 2 is erased](images/data-structure-design-randomized-set/08-remove-done-49adc119.png)

*No gap and no stale entry: vals[idx[v]] == v holds again.*

> **Note:** Update `idx[lastVal]` before you erase `val`. When `val` is itself the last value, the update rewrites its own entry and the erase then removes it. In the other order the update would put the erased key back.

## 5. GetRandom in O(1)

All stored values sit in `vals` at indices 0 to n − 1 with no gaps. So getRandom draws a random index `randomIndex` in that range and returns `vals[randomIndex]`.

![vals 1, 3 where each cell has chance 1/2 because randomIndex is 0 or 1](images/data-structure-design-randomized-set/09-get-random-cd573195.png)

*With n cells, each cell is picked with chance 1/n.*

Each value has exactly one cell, so each value has chance 1/n. With `vals = [1, 3]`, 1 and 3 each come back half of the time.

Use the uniform random tool of your language with the right bound. In C++ that is `uniform_int_distribution` with `mt19937`. Java has `nextInt(n)` and Python has `random.randrange(n)`. C# has `Next(n)` and Go has `rand.Intn(n)`. Each one returns a number from 0 to n − 1.

> **Note:** `rand() % n` in C++ is common in interviews and is accepted there. It has a tiny bias when n does not divide the range of `rand()`. Mention this trade off if you use it.

## 6. Step by Step Example

Start with an empty set and run nine calls in this order.

| Order | Calls |
|---|---|
| 1 to 4 | insert(1) then insert(2) then insert(3) then insert(2) |
| 5 to 6 | remove(2) then getRandom() |
| 7 to 9 | remove(3) then remove(5) then getRandom() |

### Insert 1 Then 2 Then 3

Each value is new, so each one is appended and gets the next index. After three calls `vals = [1, 2, 3]` and `idx = {1: 0, 2: 1, 3: 2}`. This matches the Core Idea picture.

### Insert 2 Again

2 is already a key in `idx`, so insert returns false and nothing changes.

### Remove 2

This is the example from section 4. The value 3 moves from index 2 to index 1. Then the end is popped and 2 is erased. Now `vals = [1, 3]` and `idx = {1: 0, 3: 1}`.

### Pick a Random Value

randomIndex is 0 or 1. So the call returns 1 or 3, each with chance 1/2.

### Remove 3 Which Is Last

`removeIndex = idx[3] = 1` and `lastIndex = 1`, so the value to remove is already last. 3 is copied onto itself and `idx[3] = 1` is written again. Then the end is popped and 3 is erased. The same code handles this case with no special branch.

![vals 1, 3 where removeIndex and lastIndex are both 1. So 3 is copied onto itself and popped, which leaves vals 1 and idx 1 to 0](images/data-structure-design-randomized-set/10-remove-last-38ab2875.png)

*Removing the last value needs no special case.*

### Remove 5 and Pick Again

5 is not a key, so remove returns false. Only 1 is left, so getRandom returns 1.

| Step | Call | Returns | vals | idx |
|---|---|---|---|---|
| 1 | insert(1) | true | [1] | {1: 0} |
| 2 | insert(2) | true | [1, 2] | {1: 0, 2: 1} |
| 3 | insert(3) | true | [1, 2, 3] | {1: 0, 2: 1, 3: 2} |
| 4 | insert(2) | false | [1, 2, 3] | {1: 0, 2: 1, 3: 2} |
| 5 | remove(2) | true | [1, 3] | {1: 0, 3: 1} |
| 6 | getRandom() | 1 or 3 | [1, 3] | {1: 0, 3: 1} |
| 7 | remove(3) | true | [1] | {1: 0} |
| 8 | remove(5) | false | [1] | {1: 0} |
| 9 | getRandom() | 1 | [1] | {1: 0} |

After every step `vals[idx[v]] == v` holds for each stored value. No call scanned or shifted the array.

## 7. Code Implementation

The class `RandomizedSet` keeps `vals` and `idx` in sync. `insert` and `remove` return true only when they change the set. `getRandom` returns a stored value chosen uniformly. The main function runs the nine calls from section 6 and prints each result.

C# uses PascalCase method names (`Insert`, `Remove`, `GetRandom`). Go uses exported names and a constructor `NewRandomizedSet`. Python uses snake_case, so the names become `get_random`, `remove_index` and `last_val`.

**cpp**

```cpp
#include <iostream>
#include <random>
#include <unordered_map>
#include <vector>
using namespace std;

class RandomizedSet {
    vector<int> vals;
    unordered_map<int, int> idx;
    mt19937 rng{random_device{}()};

public:
    bool insert(int val) {
        if (idx.count(val)) {
            return false;
        }
        vals.push_back(val);
        idx[val] = vals.size() - 1;
        return true;
    }

    bool remove(int val) {
        auto it = idx.find(val);
        if (it == idx.end()) {
            return false;
        }
        int removeIndex = it->second;
        int lastIndex = vals.size() - 1;
        int lastVal = vals[lastIndex];
        vals[removeIndex] = lastVal;
        idx[lastVal] = removeIndex;
        vals.pop_back();
        idx.erase(val);
        return true;
    }

    int getRandom() {
        uniform_int_distribution<int> pick(0, vals.size() - 1);
        int randomIndex = pick(rng);
        return vals[randomIndex];
    }
};

int main() {
    RandomizedSet s;
    cout << boolalpha;
    cout << "insert(1) = " << s.insert(1) << "\n";
    cout << "insert(2) = " << s.insert(2) << "\n";
    cout << "insert(3) = " << s.insert(3) << "\n";
    cout << "insert(2) = " << s.insert(2) << "\n";
    cout << "remove(2) = " << s.remove(2) << "\n";
    cout << "getRandom() = " << s.getRandom() << "\n";
    cout << "remove(3) = " << s.remove(3) << "\n";
    cout << "remove(5) = " << s.remove(5) << "\n";
    cout << "getRandom() = " << s.getRandom() << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        RandomizedSet s = new RandomizedSet();
        System.out.println("insert(1) = " + s.insert(1));
        System.out.println("insert(2) = " + s.insert(2));
        System.out.println("insert(3) = " + s.insert(3));
        System.out.println("insert(2) = " + s.insert(2));
        System.out.println("remove(2) = " + s.remove(2));
        System.out.println("getRandom() = " + s.getRandom());
        System.out.println("remove(3) = " + s.remove(3));
        System.out.println("remove(5) = " + s.remove(5));
        System.out.println("getRandom() = " + s.getRandom());
    }
}

class RandomizedSet {
    List<Integer> vals = new ArrayList<>();
    Map<Integer, Integer> idx = new HashMap<>();
    Random random = new Random();

    public boolean insert(int val) {
        if (idx.containsKey(val)) {
            return false;
        }
        vals.add(val);
        idx.put(val, vals.size() - 1);
        return true;
    }

    public boolean remove(int val) {
        if (!idx.containsKey(val)) {
            return false;
        }
        int removeIndex = idx.get(val);
        int lastIndex = vals.size() - 1;
        int lastVal = vals.get(lastIndex);
        vals.set(removeIndex, lastVal);
        idx.put(lastVal, removeIndex);
        vals.remove(lastIndex);
        idx.remove(val);
        return true;
    }

    public int getRandom() {
        int randomIndex = random.nextInt(vals.size());
        return vals.get(randomIndex);
    }
}

```

**python**

```python
import random


class RandomizedSet:
    def __init__(self):
        self.vals = []
        self.idx = {}

    def insert(self, val):
        if val in self.idx:
            return False
        self.vals.append(val)
        self.idx[val] = len(self.vals) - 1
        return True

    def remove(self, val):
        if val not in self.idx:
            return False
        remove_index = self.idx[val]
        last_index = len(self.vals) - 1
        last_val = self.vals[last_index]
        self.vals[remove_index] = last_val
        self.idx[last_val] = remove_index
        self.vals.pop()
        del self.idx[val]
        return True

    def get_random(self):
        random_index = random.randrange(len(self.vals))
        return self.vals[random_index]


if __name__ == "__main__":
    s = RandomizedSet()
    print("insert(1) =", str(s.insert(1)).lower())
    print("insert(2) =", str(s.insert(2)).lower())
    print("insert(3) =", str(s.insert(3)).lower())
    print("insert(2) =", str(s.insert(2)).lower())
    print("remove(2) =", str(s.remove(2)).lower())
    print("get_random() =", s.get_random())
    print("remove(3) =", str(s.remove(3)).lower())
    print("remove(5) =", str(s.remove(5)).lower())
    print("get_random() =", s.get_random())
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class RandomizedSet
{
    private readonly List<int> vals = new List<int>();
    private readonly Dictionary<int, int> idx = new Dictionary<int, int>();
    private readonly Random random = new Random();

    public bool Insert(int val)
    {
        if (idx.ContainsKey(val))
        {
            return false;
        }
        vals.Add(val);
        idx[val] = vals.Count - 1;
        return true;
    }

    public bool Remove(int val)
    {
        if (!idx.TryGetValue(val, out int removeIndex))
        {
            return false;
        }
        int lastIndex = vals.Count - 1;
        int lastVal = vals[lastIndex];
        vals[removeIndex] = lastVal;
        idx[lastVal] = removeIndex;
        vals.RemoveAt(lastIndex);
        idx.Remove(val);
        return true;
    }

    public int GetRandom()
    {
        int randomIndex = random.Next(vals.Count);
        return vals[randomIndex];
    }
}

public class Program
{
    static string Show(bool b)
    {
        return b ? "true" : "false";
    }

    static void Main()
    {
        RandomizedSet s = new RandomizedSet();
        Console.WriteLine("Insert(1) = " + Show(s.Insert(1)));
        Console.WriteLine("Insert(2) = " + Show(s.Insert(2)));
        Console.WriteLine("Insert(3) = " + Show(s.Insert(3)));
        Console.WriteLine("Insert(2) = " + Show(s.Insert(2)));
        Console.WriteLine("Remove(2) = " + Show(s.Remove(2)));
        Console.WriteLine("GetRandom() = " + s.GetRandom());
        Console.WriteLine("Remove(3) = " + Show(s.Remove(3)));
        Console.WriteLine("Remove(5) = " + Show(s.Remove(5)));
        Console.WriteLine("GetRandom() = " + s.GetRandom());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math/rand"
)

type RandomizedSet struct {
	vals []int
	idx  map[int]int
}

func NewRandomizedSet() *RandomizedSet {
	return &RandomizedSet{vals: []int{}, idx: map[int]int{}}
}

func (s *RandomizedSet) Insert(val int) bool {
	if _, ok := s.idx[val]; ok {
		return false
	}
	s.vals = append(s.vals, val)
	s.idx[val] = len(s.vals) - 1
	return true
}

func (s *RandomizedSet) Remove(val int) bool {
	removeIndex, ok := s.idx[val]
	if !ok {
		return false
	}
	lastIndex := len(s.vals) - 1
	lastVal := s.vals[lastIndex]
	s.vals[removeIndex] = lastVal
	s.idx[lastVal] = removeIndex
	s.vals = s.vals[:lastIndex]
	delete(s.idx, val)
	return true
}

func (s *RandomizedSet) GetRandom() int {
	randomIndex := rand.Intn(len(s.vals))
	return s.vals[randomIndex]
}

func main() {
	s := NewRandomizedSet()
	fmt.Println("Insert(1) =", s.Insert(1))
	fmt.Println("Insert(2) =", s.Insert(2))
	fmt.Println("Insert(3) =", s.Insert(3))
	fmt.Println("Insert(2) =", s.Insert(2))
	fmt.Println("Remove(2) =", s.Remove(2))
	fmt.Println("GetRandom() =", s.GetRandom())
	fmt.Println("Remove(3) =", s.Remove(3))
	fmt.Println("Remove(5) =", s.Remove(5))
	fmt.Println("GetRandom() =", s.GetRandom())
}
```

- `insert` checks the map first, so a duplicate costs one O(1) lookup and changes nothing.
- `idx[val] = size − 1` stores the index of the cell that was just appended.
- In `remove`, `removeIndex` is the hole and `lastVal` is the value that fills it. The map entry for `lastVal` is fixed before `val` is erased, so removing the last value also works.
- Popping the end never shifts other elements. The code uses `pop_back`, `remove(lastIndex)`, `pop()`, `RemoveAt(lastIndex)` and `vals[:lastIndex]`. In Java `lastIndex` is an `int`, so `remove` removes by index and not by value.
- The random generator is created once with the object. Creating a new one on every call can repeat the same numbers.
- main returns the same values as the table in section 6. Over 100,000 calls on `[1, 3]` each value came back close to 50,000 times.

## 8. The Duplicates Variant

A common follow up is LeetCode 381, Insert Delete GetRandom O(1) Duplicates allowed. Here the same value may be stored many times. getRandom must give every stored copy the same chance.

getRandom does not change. A value stored twice owns two cells in `vals`, so a random index already returns it twice as often.

The map must change. One value can now live at several indices, so `idx` maps each value to a **set of indices**.

![vals 4, 4, 7. idx sends 4 to the set 0 and 1 and 7 to the set 2. So getRandom returns 4 with chance 2/3 and 7 with chance 1/3](images/data-structure-design-randomized-set/11-duplicates-575978b8.png)

*Two copies of 4 mean two cells, so 4 comes back 2/3 of the time.*

- `insert` always appends and adds the new index to `idx[val]`. It returns true only if `val` was not stored right before this call.
- `remove` takes any one index from `idx[val]` as `removeIndex` and drops it from that set.
- It copies `lastVal` into the hole and adds `removeIndex` to `idx[lastVal]`. Then it removes `lastIndex` from that set. Add first and remove second. This way the index is gone at the end even when removeIndex equals lastIndex.
- Pop the end. Erase `val` from the map when its set becomes empty.

### Remove One Copy of 4

Start with `vals = [4, 4, 7]` and `idx = {4: {0, 1}, 7: {2}}`. Say the set hands us index 0, so `idx[4] = {1}`. The last value is 7 at index 2. Copy it to index 0, add index 0 to `idx[7]` and remove index 2. Now `idx[7] = {0}`. Pop the end to get `vals = [7, 4]`.

![vals 7, 4 after removing one 4. idx sends 7 to the set 0 and 4 to the set 1](images/data-structure-design-randomized-set/12-duplicates-remove-8d580604.png)

*One 4 is gone and 7 moved from index 2 to index 0.*

If the set had handed us index 1, then 7 would move to index 1 and the result would be `vals = [4, 7]`. Both results are correct because order does not matter. The main function below inserts 4, 4 and 7, removes one 4 and then prints a random pick.

**cpp**

```cpp
#include <iostream>
#include <random>
#include <unordered_map>
#include <unordered_set>
#include <vector>
using namespace std;

class RandomizedCollection {
    vector<int> vals;
    unordered_map<int, unordered_set<int>> idx;
    mt19937 rng{random_device{}()};

public:
    bool insert(int val) {
        bool isNew = idx.find(val) == idx.end();
        vals.push_back(val);
        idx[val].insert(vals.size() - 1);
        return isNew;
    }

    bool remove(int val) {
        auto it = idx.find(val);
        if (it == idx.end()) {
            return false;
        }
        int removeIndex = *it->second.begin();
        it->second.erase(removeIndex);
        int lastIndex = vals.size() - 1;
        int lastVal = vals[lastIndex];
        vals[removeIndex] = lastVal;
        idx[lastVal].insert(removeIndex);
        idx[lastVal].erase(lastIndex);
        vals.pop_back();
        if (idx[val].empty()) {
            idx.erase(val);
        }
        return true;
    }

    int getRandom() {
        uniform_int_distribution<int> pick(0, vals.size() - 1);
        int randomIndex = pick(rng);
        return vals[randomIndex];
    }
};

int main() {
    RandomizedCollection c;
    cout << boolalpha;
    cout << "insert(4) = " << c.insert(4) << "\n";
    cout << "insert(4) = " << c.insert(4) << "\n";
    cout << "insert(7) = " << c.insert(7) << "\n";
    cout << "remove(4) = " << c.remove(4) << "\n";
    cout << "getRandom() = " << c.getRandom() << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        RandomizedCollection c = new RandomizedCollection();
        System.out.println("insert(4) = " + c.insert(4));
        System.out.println("insert(4) = " + c.insert(4));
        System.out.println("insert(7) = " + c.insert(7));
        System.out.println("remove(4) = " + c.remove(4));
        System.out.println("getRandom() = " + c.getRandom());
    }
}

class RandomizedCollection {
    List<Integer> vals = new ArrayList<>();
    Map<Integer, Set<Integer>> idx = new HashMap<>();
    Random random = new Random();

    public boolean insert(int val) {
        boolean isNew = !idx.containsKey(val);
        vals.add(val);
        idx.computeIfAbsent(val, k -> new HashSet<>()).add(vals.size() - 1);
        return isNew;
    }

    public boolean remove(int val) {
        if (!idx.containsKey(val)) {
            return false;
        }
        int removeIndex = idx.get(val).iterator().next();
        idx.get(val).remove(removeIndex);
        int lastIndex = vals.size() - 1;
        int lastVal = vals.get(lastIndex);
        vals.set(removeIndex, lastVal);
        idx.get(lastVal).add(removeIndex);
        idx.get(lastVal).remove(lastIndex);
        vals.remove(lastIndex);
        if (idx.get(val).isEmpty()) {
            idx.remove(val);
        }
        return true;
    }

    public int getRandom() {
        int randomIndex = random.nextInt(vals.size());
        return vals.get(randomIndex);
    }
}

```

**python**

```python
import random
from collections import defaultdict


class RandomizedCollection:
    def __init__(self):
        self.vals = []
        self.idx = defaultdict(set)

    def insert(self, val):
        is_new = val not in self.idx
        self.vals.append(val)
        self.idx[val].add(len(self.vals) - 1)
        return is_new

    def remove(self, val):
        if val not in self.idx:
            return False
        remove_index = self.idx[val].pop()
        last_index = len(self.vals) - 1
        last_val = self.vals[last_index]
        self.vals[remove_index] = last_val
        self.idx[last_val].add(remove_index)
        self.idx[last_val].discard(last_index)
        self.vals.pop()
        if not self.idx[val]:
            del self.idx[val]
        return True

    def get_random(self):
        random_index = random.randrange(len(self.vals))
        return self.vals[random_index]


if __name__ == "__main__":
    c = RandomizedCollection()
    print("insert(4) =", str(c.insert(4)).lower())
    print("insert(4) =", str(c.insert(4)).lower())
    print("insert(7) =", str(c.insert(7)).lower())
    print("remove(4) =", str(c.remove(4)).lower())
    print("get_random() =", c.get_random())
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class RandomizedCollection
{
    private readonly List<int> vals = new List<int>();
    private readonly Dictionary<int, HashSet<int>> idx = new Dictionary<int, HashSet<int>>();
    private readonly Random random = new Random();

    public bool Insert(int val)
    {
        bool isNew = !idx.ContainsKey(val);
        if (isNew)
        {
            idx[val] = new HashSet<int>();
        }
        vals.Add(val);
        idx[val].Add(vals.Count - 1);
        return isNew;
    }

    public bool Remove(int val)
    {
        if (!idx.TryGetValue(val, out HashSet<int> positions))
        {
            return false;
        }
        int removeIndex = 0;
        foreach (int i in positions)
        {
            removeIndex = i;
            break;
        }
        positions.Remove(removeIndex);
        int lastIndex = vals.Count - 1;
        int lastVal = vals[lastIndex];
        vals[removeIndex] = lastVal;
        idx[lastVal].Add(removeIndex);
        idx[lastVal].Remove(lastIndex);
        vals.RemoveAt(lastIndex);
        if (positions.Count == 0)
        {
            idx.Remove(val);
        }
        return true;
    }

    public int GetRandom()
    {
        int randomIndex = random.Next(vals.Count);
        return vals[randomIndex];
    }
}

public class Program
{
    static string Show(bool b)
    {
        return b ? "true" : "false";
    }

    static void Main()
    {
        RandomizedCollection c = new RandomizedCollection();
        Console.WriteLine("Insert(4) = " + Show(c.Insert(4)));
        Console.WriteLine("Insert(4) = " + Show(c.Insert(4)));
        Console.WriteLine("Insert(7) = " + Show(c.Insert(7)));
        Console.WriteLine("Remove(4) = " + Show(c.Remove(4)));
        Console.WriteLine("GetRandom() = " + c.GetRandom());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math/rand"
)

type RandomizedCollection struct {
	vals []int
	idx  map[int]map[int]bool
}

func NewRandomizedCollection() *RandomizedCollection {
	return &RandomizedCollection{vals: []int{}, idx: map[int]map[int]bool{}}
}

func (c *RandomizedCollection) Insert(val int) bool {
	_, found := c.idx[val]
	if !found {
		c.idx[val] = map[int]bool{}
	}
	c.vals = append(c.vals, val)
	c.idx[val][len(c.vals)-1] = true
	return !found
}

func (c *RandomizedCollection) Remove(val int) bool {
	positions, found := c.idx[val]
	if !found {
		return false
	}
	removeIndex := 0
	for i := range positions {
		removeIndex = i
		break
	}
	delete(positions, removeIndex)
	lastIndex := len(c.vals) - 1
	lastVal := c.vals[lastIndex]
	c.vals[removeIndex] = lastVal
	c.idx[lastVal][removeIndex] = true
	delete(c.idx[lastVal], lastIndex)
	c.vals = c.vals[:lastIndex]
	if len(c.idx[val]) == 0 {
		delete(c.idx, val)
	}
	return true
}

func (c *RandomizedCollection) GetRandom() int {
	randomIndex := rand.Intn(len(c.vals))
	return c.vals[randomIndex]
}

func main() {
	c := NewRandomizedCollection()
	fmt.Println("Insert(4) =", c.Insert(4))
	fmt.Println("Insert(4) =", c.Insert(4))
	fmt.Println("Insert(7) =", c.Insert(7))
	fmt.Println("Remove(4) =", c.Remove(4))
	fmt.Println("GetRandom() =", c.GetRandom())
}
```

> 💡 **Only the map changes: value → set of indices.** The move last and pop trick and getRandom stay the same.

## 9. Time and Space Complexity

Every call does a fixed number of array steps and hash map steps, so each one is O(1) on average.

| Operation | Time | Space | Why |
|---|---|---|---|
| insert(val) | O(1) average | O(1) | One lookup, one append, one map write |
| remove(val) | O(1) average | O(1) | One lookup, one copy, one pop, two map writes |
| getRandom() | O(1) | O(1) | One random index and one array read |
| Whole structure | O(1) per call | O(n) | One cell and one map entry per value |
| Duplicates variant | O(1) average | O(n) | Same steps plus O(1) set operations |

Insert and remove are O(1) on **average** because a hash map is O(1) only on average. If many keys land in one bucket, one map call can take up to O(n). A good hash function makes this very rare.

getRandom never touches the map, so it is O(1) even in the worst case. The append in insert is amortised O(1). A rare resize copies all n values, but doubling keeps the total for n appends at O(n).

Space is O(n) for n stored values, with one array cell and one map entry per value. In the variant the total size of all index sets is also n.

## 10. Common Mistakes

These are the bugs beginners hit most often with this design.

- **Not updating the moved value.** After copying `lastVal` into the hole, `idx[lastVal]` still points at the old last index. That slot is popped. Fix: always set `idx[lastVal] = removeIndex`.
- **Erasing before updating.** If `val` is the last value, erasing it first and then writing `idx[lastVal]` puts the removed value back into the map. Fix: update the moved value first and erase `val` last.
- **Deleting from the middle of the array.** Calling `erase` or `remove` at `removeIndex` shifts every later element. That is O(n), and it also makes every stored index after it wrong. Fix: fill the hole with the last value and pop the end.
- **Checking membership with `idx[val]` in C++.** The `[]` operator creates a missing key with index 0, so the set now claims to hold `val`. Fix: use `idx.count(val)` or `idx.find(val)`.
- **An unfair or repeated random pick.** Some people pick a random bucket or use the wrong bound such as n − 1. Others seed a new generator with the clock inside every call. Fix: create the generator once and draw a uniform index from 0 to n − 1.
- **Keeping one index per value when values repeat.** The map then forgets all but one copy. Fix: in the duplicates variant map each value to a set of indices.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for a **random element** of a collection that keeps changing.
- Insert and delete by value must also be fast, usually O(1).
- The order of the elements does not matter, so moving the last element into a hole is allowed.
- Phrases such as "design a data structure", "each element equally likely" or "O(1) for every operation".

![Decision chart. If a random pick plus insert and delete is needed, use an array plus a map from value to index. Map to a set of indices when values can repeat. Otherwise a plain hash set or array is enough](images/data-structure-design-randomized-set/13-when-to-use-9fa05410.png)

*Random pick with fast updates means array plus map.*

### Classic Problems

- Insert Delete GetRandom O(1), LeetCode 380 (this doc)
- Insert Delete GetRandom O(1) Duplicates allowed, LeetCode 381 (section 8)
- Random Pick with Blacklist, LeetCode 710 (it maps blocked numbers onto free ones at the end, which is a similar remap idea)
- Random Pick Index, LeetCode 398 (a random index among repeated values)
- LRU Cache, LeetCode 146 (another design that pairs a hash map with a second structure)

## 12. Key Takeaways

- A Randomized Set supports insert, remove and getRandom, each in average O(1) time.
- An array alone gives a fair random pick but a slow remove. A hash set alone gives a fast remove but no fair random pick.
- Join them: `vals` holds the values with no gaps and `idx` maps each value to its index.
- To remove a value, move the last value into its hole and update that index. Then pop the end. A set has no order, so this is allowed.
- Keep `vals[idx[v]] == v` true after every call. Update the moved value before you erase the removed one.
- When values can repeat, map each value to a set of indices. getRandom stays the same.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Insert Delete GetRandom O(1)](https://leetcode.com/problems/insert-delete-getrandom-o1/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/insert-delete-getrandom-o1.md) |
| 2 | [Insert Delete GetRandom O(1) - Duplicates allowed](https://leetcode.com/problems/insert-delete-getrandom-o1-duplicates-allowed/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/insert-delete-getrandom-o1-duplicates-allowed.md) |
