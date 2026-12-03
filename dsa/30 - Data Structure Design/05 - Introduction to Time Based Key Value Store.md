# Introduction to Time Based Key Value Store

*Data Structure Design › Time Based Key Value Store*

> Learn why storing timestamped values per key naturally reduces get queries to a binary search floor lookup on an already sorted sequence

Source: https://algorithmxlr8.io/dsa-topic/data-structure-design-time-based-key-value-store

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/data-structure-design-time-based-key-value-store-d3583f3e7267b0ec53e9.mp4)

[![Video lesson](images/data-structure-design-time-based-key-value-store/video-poster.webp)](https://media.algorithmxlr8.io/dsa/data-structure-design-time-based-key-value-store-d3583f3e7267b0ec53e9.mp4)

## Introduction

A **Time Based Key Value Store** is a map that saves every value together with the time it was written. A read asks for the value a key had at some moment in the past or the present.

Think of a price board in a shop. The owner writes a new price on a card each time it changes and keeps the old cards in order. If you ask "what was the price on day 12?", you look for the last card written on or before day 12.

This is LeetCode 981 and a common interview design question. It looks like a hashing task. The real test is to spot that every read is a **binary search** for the latest time that is not after the asked time.

By the end of this doc you will be able to design this store and code it yourself in five languages.

![get(foo, 5) finds the history of foo with times 1 and 4. The largest time not above 5 is 4, so it returns bar2](images/data-structure-design-time-based-key-value-store/01-overview-20ea65e7.png)

*A read finds the key, then searches its history for the last write at or before the asked time.*

## 1. The Problem It Solves

Design a class `TimeMap` with two operations.

- **`set(key, value, timestamp)`** stores `value` for `key` at time `timestamp`. Every call adds a new entry. Nothing is overwritten.
- **`get(key, timestamp)`** returns the value stored for `key` at the **largest stored timestamp that is ≤ `timestamp`**. If there is none, it returns an empty string `""`.

The problem makes one promise. The timestamps passed to `set` are **strictly increasing**. So each new write for a key has a bigger time than every earlier write for it.

Two cases return `""`. The key was never set, or every stored time for the key is bigger than the asked time.

Read the rule carefully. It does not want an exact match and it does not want the closest time. With times 1 and 4 stored, `get("foo", 100)` returns the value at 4. That is because 4 is the largest time that does not pass 100.

### The Naive Way

Keep a list of `(timestamp, value)` pairs for each key. For a read, scan the list from the end and stop at the first time that is ≤ the asked time.

Say `foo` was written 6 times with values `bar1` to `bar6`. The times were 1, 4, 7, 10, 13 and 16. A read for time 2 checks 16, 13, 10, 7 and 4. All of them are too big, so the scan only stops at 1.

![Six entries for foo with times 1 to 16. Scanning from the end for time 2 checks 16, 13, 10, 7 and 4. All are too big, and the scan stops at time 1 with bar1](images/data-structure-design-time-based-key-value-store/02-naive-scan-3a21d7d4.png)

*The scan from the end needs 6 checks to answer get(foo, 2).*

### Why the Naive Way Is Slow

A key with n writes can need n checks for one read. So each `get` costs **O(n)**. Hot keys are written often, so they have the longest histories and the slowest reads.

With 100,000 writes on one key and 100,000 reads, the scans can cost about 10 billion checks.

## 2. The Core Idea

Because timestamps only grow, each key's list is **already sorted by time** the moment it is written. We never sort anything. We only append.

Now ask one yes or no question about every entry: is its time ≤ the asked time? In a sorted list the answers are all yes first, then all no. The answer to `get` is the **last yes**.

![History times 1, 4 and 7 are yes for t ≤ 12. Time 10 is the last yes and the floor. Times 13 and 16 are no](images/data-structure-design-time-based-key-value-store/03-core-idea-b9f09a96.png)

*For get(foo, 12) the first four answers are yes and the last two are no. The floor is the last yes.*

The largest element that is ≤ a target is called the **floor** of the target (some books say **predecessor**). So `get` is a floor query on a sorted list.

Finding the boundary between yes and no is exactly what **binary search** does. It checks the middle and throws away half the list. Then it repeats, so it needs only O(log n) checks.

> 💡 **Strictly increasing timestamps → each key's history is sorted → get is a floor binary search in O(log n).**

Why is this safe? Binary search only works on sorted data. Here we do not build the sorted order ourselves. The problem guarantees it, and appending at the end never breaks it.

## 3. The Design

We use a **hash map** called `store`. Its key is the string key. Its value is a dynamic array (vector or list) of entries called the key's **history**.

Each **entry** holds one write: a `timestamp` and a `value`. The history keeps the entries in the order they were written.

![The hash map store has two keys. foo points to a history with times 1 and 4. love points to a history with times 10 and 20](images/data-structure-design-time-based-key-value-store/04-design-25c17bb9.png)

*One hash map, one sorted history per key.*

The hash map finds a key's history in O(1) on average. The history then answers time questions with binary search.

### How Set Works

`set` appends the new entry at the end of the key's history. If the key is new, it first creates an empty history.

For example, after `set("foo", "bar1", 1)` the history is `[(1, bar1)]`. After `set("foo", "bar2", 4)` it is `[(1, bar1), (4, bar2)]`.

![History of foo. Entry t=1 bar1 is already stored. Entry t=4 bar2 is appended at the end, and the list stays sorted because 4 > 1](images/data-structure-design-time-based-key-value-store/05-append-7813477a.png)

*Appending keeps the history sorted because 4 is bigger than 1.*

A balanced tree or sorted map per key would also be correct. But it pays O(log n) on every write to handle out of order inserts. This problem never has those. A plain array append is O(1) amortized and simpler.

> **Note:** **Amortized** O(1) means most appends are instant. The rare resize of a full array is spread over many calls, so the average cost stays constant.

## 4. The Floor Binary Search

`get` runs a binary search on the key's history with three variables.

- `lo` and `hi` are the first and last index still being searched. They start at 0 and `history.size() − 1`.
- `mid = lo + (hi − lo) / 2` is the middle index. This form avoids overflow when `lo + hi` is very large.
- `floorIdx` is the best answer found so far. It starts at −1, which means "no floor found yet".

### The Rule at Each Step

Look at `history[mid].timestamp` and compare it with the asked time. We call the asked time the **target**.

![Decision chart. If historymid.timestamp ≤ target then floorIdx = mid and lo = mid + 1. Otherwise hi = mid − 1. The loop runs while lo ≤ hi and the answer is floorIdx](images/data-structure-design-time-based-key-value-store/06-floor-rule-707bad24.png)

*A yes saves mid and looks right. A no looks left.*

- **Yes, it is ≤ target.** `mid` is a valid floor, so save it in `floorIdx`. A later entry might also be valid, so search the right half: `lo = mid + 1`.
- **No, it is bigger.** `mid` and everything after it are too late, so search the left half: `hi = mid − 1`.

The loop runs while `lo ≤ hi`. When it stops, `floorIdx` is the last yes. That is the floor. If it is still −1, no entry was ≤ target and `get` returns `""`.

Why is the result the largest valid index? Every yes moves `lo` past the saved index, so a later save is always further right. Every no only removes entries that are too big. So the last saved index is the rightmost yes.

> 💡 **On yes, save mid and go right. On no, go left. The last saved index is the floor.**

## 5. Step by Step Example

Let us run a full sequence of calls on the key `"foo"`, starting from an empty store.

### The Call Trace

| Call | History of foo after the call | Result | Why |
|---|---|---|---|
| set("foo", "bar1", 1) | (1, bar1) | none | First write makes a new history |
| get("foo", 1) | (1, bar1) | "bar1" | Exact match at time 1 |
| get("foo", 2) | (1, bar1) | "bar1" | No time 2, so the floor is 1 |
| set("foo", "bar2", 4) | (1, bar1), (4, bar2) | none | Appended and still sorted as 4 > 1 |
| get("foo", 4) | (1, bar1), (4, bar2) | "bar2" | Exact match at time 4 |
| get("foo", 5) | (1, bar1), (4, bar2) | "bar2" | No time 5, so the floor is 4 |
| get("foo", 0) | (1, bar1), (4, bar2) | "" | Even time 1 is bigger than 0 |

Take `get("foo", 5)` by hand. We start with `lo = 0` and `hi = 1`, so `mid = 0`. Time 1 ≤ 5, so `floorIdx = 0` and `lo = 1`. Now `mid = 1`. Time 4 ≤ 5, so `floorIdx = 1` and `lo = 2`. Now `lo > hi`, so the loop stops and returns `"bar2"`.

### A Longer History

Now four more writes: `set("foo", "bar3", 7)`, `set("foo", "bar4", 10)`, `set("foo", "bar5", 13)` and `set("foo", "bar6", 16)`. The history has 6 entries with times 1, 4, 7, 10, 13 and 16.

We run `get("foo", 12)`, so the target is 12. At the start `lo = 0`, `hi = 5` and `floorIdx = −1`.

### First Middle Check

`mid = 0 + (5 − 0) / 2 = 2`. Time 7 ≤ 12, so this is a yes. Save `floorIdx = 2` and go right with `lo = 3`.

![lo at index 0, mid at index 2 with time 7 and hi at index 5. 7 ≤ 12 so floorIdx = 2 and lo = 3](images/data-structure-design-time-based-key-value-store/07-search-step-1-589bef18.png)

*Step 1: time 7 fits, so it is saved and the search moves right.*

### The Middle Is Too Late

`mid = 3 + (5 − 3) / 2 = 4`. Time 13 > 12, so this is a no. Go left with `hi = 3`. `floorIdx` stays 2.

![Indices 0 to 2 are ruled out. lo is at 3, mid at 4 with time 13 and hi at 5. 13 > 12 so hi = 3 and floorIdx stays 2](images/data-structure-design-time-based-key-value-store/08-search-step-2-073d4d0e.png)

*Step 2: time 13 is too late, so the search moves left.*

### The Last Candidate

`mid = 3 + (3 − 3) / 2 = 3`. Time 10 ≤ 12, so this is a yes. Save `floorIdx = 3` and set `lo = 4`. Now `lo = 4 > hi = 3`, so the loop stops.

![Only index 3 is left, with time 10 and value bar4. 10 ≤ 12 so floorIdx = 3. Now lo = 4 > hi = 3, so the search stops and returns bar4](images/data-structure-design-time-based-key-value-store/09-search-step-3-770dc71f.png)

*Step 3: time 10 fits. The range is now empty and the answer is bar4.*

| Step | lo | hi | mid | history[mid] | Check | floorIdx after |
|---|---|---|---|---|---|---|
| 1 | 0 | 5 | 2 | (7, bar3) | 7 ≤ 12, go right | 2 |
| 2 | 3 | 5 | 4 | (13, bar5) | 13 > 12, go left | 2 |
| 3 | 3 | 3 | 3 | (10, bar4) | 10 ≤ 12, go right | 3 |

The answer is **`"bar4"`**, written at time 10. Binary search needed 3 checks. On 6 entries it never needs more than 3. The scan from the end needed 6 for `get("foo", 2)`.

### No Floor at All

Go back to the 2 entry history and run `get("foo", 0)`. We start with `lo = 0` and `hi = 1`, so `mid = 0`. Time 1 > 0 is a no, so `hi = −1`.

![History with times 1 and 4. Time 1 at mid = 0 is bigger than 0, so hi = −1. The loop ends with floorIdx = −1 and get returns an empty string](images/data-structure-design-time-based-key-value-store/10-no-floor-e1a67638.png)

*No time is ≤ 0, so floorIdx stays −1 and get returns "".*

`lo = 0 > hi = −1`, so the loop ends with `floorIdx = −1` and `get` returns `""`.

## 6. Code Implementation

`TimeMap` keeps one sorted history per key. `set` appends an entry. `get` runs the floor binary search and returns the value, or `""` if there is no floor.

C# uses PascalCase names (`Set`, `Get`) and Go uses `Set`, `Get` and a `Constructor` function, as LeetCode expects. Python stores each entry as a tuple `(timestamp, value)` and names the floor index `floor_idx`.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <vector>
using namespace std;

struct Entry {
    int timestamp;
    string value;
};

class TimeMap {
public:
    unordered_map<string, vector<Entry>> store;

    void set(const string& key, const string& value, int timestamp) {
        store[key].push_back({timestamp, value});
    }

    string get(const string& key, int timestamp) {
        auto it = store.find(key);
        if (it == store.end()) {
            return "";
        }
        const vector<Entry>& history = it->second;
        int lo = 0;
        int hi = (int)history.size() - 1;
        int floorIdx = -1;
        while (lo <= hi) {
            int mid = lo + (hi - lo) / 2;
            if (history[mid].timestamp <= timestamp) {
                floorIdx = mid;
                lo = mid + 1;
            } else {
                hi = mid - 1;
            }
        }
        if (floorIdx == -1) {
            return "";
        }
        return history[floorIdx].value;
    }
};

int main() {
    TimeMap tm;
    tm.set("foo", "bar1", 1);
    cout << "get(\"foo\", 1) = \"" << tm.get("foo", 1) << "\"" << endl;
    cout << "get(\"foo\", 2) = \"" << tm.get("foo", 2) << "\"" << endl;
    tm.set("foo", "bar2", 4);
    cout << "get(\"foo\", 4) = \"" << tm.get("foo", 4) << "\"" << endl;
    cout << "get(\"foo\", 5) = \"" << tm.get("foo", 5) << "\"" << endl;
    cout << "get(\"foo\", 0) = \"" << tm.get("foo", 0) << "\"" << endl;
    tm.set("foo", "bar3", 7);
    tm.set("foo", "bar4", 10);
    tm.set("foo", "bar5", 13);
    tm.set("foo", "bar6", 16);
    cout << "get(\"foo\", 12) = \"" << tm.get("foo", 12) << "\"" << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        TimeMap tm = new TimeMap();
        tm.set("foo", "bar1", 1);
        System.out.println("get(\"foo\", 1) = \"" + tm.get("foo", 1) + "\"");
        System.out.println("get(\"foo\", 2) = \"" + tm.get("foo", 2) + "\"");
        tm.set("foo", "bar2", 4);
        System.out.println("get(\"foo\", 4) = \"" + tm.get("foo", 4) + "\"");
        System.out.println("get(\"foo\", 5) = \"" + tm.get("foo", 5) + "\"");
        System.out.println("get(\"foo\", 0) = \"" + tm.get("foo", 0) + "\"");
        tm.set("foo", "bar3", 7);
        tm.set("foo", "bar4", 10);
        tm.set("foo", "bar5", 13);
        tm.set("foo", "bar6", 16);
        System.out.println("get(\"foo\", 12) = \"" + tm.get("foo", 12) + "\"");
    }
}

class TimeMap {
    static class Entry {
        int timestamp;
        String value;

        Entry(int timestamp, String value) {
            this.timestamp = timestamp;
            this.value = value;
        }
    }

    Map<String, List<Entry>> store = new HashMap<>();

    void set(String key, String value, int timestamp) {
        store.computeIfAbsent(key, k -> new ArrayList<>()).add(new Entry(timestamp, value));
    }

    String get(String key, int timestamp) {
        List<Entry> history = store.get(key);
        if (history == null) {
            return "";
        }
        int lo = 0;
        int hi = history.size() - 1;
        int floorIdx = -1;
        while (lo <= hi) {
            int mid = lo + (hi - lo) / 2;
            if (history.get(mid).timestamp <= timestamp) {
                floorIdx = mid;
                lo = mid + 1;
            } else {
                hi = mid - 1;
            }
        }
        if (floorIdx == -1) {
            return "";
        }
        return history.get(floorIdx).value;
    }
}

```

**python**

```python
class TimeMap:
    def __init__(self):
        self.store = {}

    def set(self, key, value, timestamp):
        self.store.setdefault(key, []).append((timestamp, value))

    def get(self, key, timestamp):
        if key not in self.store:
            return ""
        history = self.store[key]
        lo = 0
        hi = len(history) - 1
        floor_idx = -1
        while lo <= hi:
            mid = lo + (hi - lo) // 2
            if history[mid][0] <= timestamp:
                floor_idx = mid
                lo = mid + 1
            else:
                hi = mid - 1
        if floor_idx == -1:
            return ""
        return history[floor_idx][1]


if __name__ == "__main__":
    tm = TimeMap()
    tm.set("foo", "bar1", 1)
    print('get("foo", 1) = "' + tm.get("foo", 1) + '"')
    print('get("foo", 2) = "' + tm.get("foo", 2) + '"')
    tm.set("foo", "bar2", 4)
    print('get("foo", 4) = "' + tm.get("foo", 4) + '"')
    print('get("foo", 5) = "' + tm.get("foo", 5) + '"')
    print('get("foo", 0) = "' + tm.get("foo", 0) + '"')
    tm.set("foo", "bar3", 7)
    tm.set("foo", "bar4", 10)
    tm.set("foo", "bar5", 13)
    tm.set("foo", "bar6", 16)
    print('get("foo", 12) = "' + tm.get("foo", 12) + '"')
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Entry
{
    public int Timestamp;
    public string Value;

    public Entry(int timestamp, string value)
    {
        Timestamp = timestamp;
        Value = value;
    }
}

public class TimeMap
{
    private readonly Dictionary<string, List<Entry>> store = new Dictionary<string, List<Entry>>();

    public void Set(string key, string value, int timestamp)
    {
        if (!store.TryGetValue(key, out List<Entry> history))
        {
            history = new List<Entry>();
            store[key] = history;
        }
        history.Add(new Entry(timestamp, value));
    }

    public string Get(string key, int timestamp)
    {
        if (!store.TryGetValue(key, out List<Entry> history))
        {
            return "";
        }
        int lo = 0;
        int hi = history.Count - 1;
        int floorIdx = -1;
        while (lo <= hi)
        {
            int mid = lo + (hi - lo) / 2;
            if (history[mid].Timestamp <= timestamp)
            {
                floorIdx = mid;
                lo = mid + 1;
            }
            else
            {
                hi = mid - 1;
            }
        }
        if (floorIdx == -1)
        {
            return "";
        }
        return history[floorIdx].Value;
    }
}

public class Program
{
    static void Main()
    {
        TimeMap tm = new TimeMap();
        tm.Set("foo", "bar1", 1);
        Console.WriteLine("get(\"foo\", 1) = \"" + tm.Get("foo", 1) + "\"");
        Console.WriteLine("get(\"foo\", 2) = \"" + tm.Get("foo", 2) + "\"");
        tm.Set("foo", "bar2", 4);
        Console.WriteLine("get(\"foo\", 4) = \"" + tm.Get("foo", 4) + "\"");
        Console.WriteLine("get(\"foo\", 5) = \"" + tm.Get("foo", 5) + "\"");
        Console.WriteLine("get(\"foo\", 0) = \"" + tm.Get("foo", 0) + "\"");
        tm.Set("foo", "bar3", 7);
        tm.Set("foo", "bar4", 10);
        tm.Set("foo", "bar5", 13);
        tm.Set("foo", "bar6", 16);
        Console.WriteLine("get(\"foo\", 12) = \"" + tm.Get("foo", 12) + "\"");
    }
}
```

**go**

```go
package main

import "fmt"

type Entry struct {
	timestamp int
	value     string
}

type TimeMap struct {
	store map[string][]Entry
}

func Constructor() TimeMap {
	return TimeMap{store: map[string][]Entry{}}
}

func (tm *TimeMap) Set(key string, value string, timestamp int) {
	tm.store[key] = append(tm.store[key], Entry{timestamp, value})
}

func (tm *TimeMap) Get(key string, timestamp int) string {
	history, ok := tm.store[key]
	if !ok {
		return ""
	}
	lo := 0
	hi := len(history) - 1
	floorIdx := -1
	for lo <= hi {
		mid := lo + (hi-lo)/2
		if history[mid].timestamp <= timestamp {
			floorIdx = mid
			lo = mid + 1
		} else {
			hi = mid - 1
		}
	}
	if floorIdx == -1 {
		return ""
	}
	return history[floorIdx].value
}

func main() {
	tm := Constructor()
	tm.Set("foo", "bar1", 1)
	fmt.Printf("get(\"foo\", 1) = %q\n", tm.Get("foo", 1))
	fmt.Printf("get(\"foo\", 2) = %q\n", tm.Get("foo", 2))
	tm.Set("foo", "bar2", 4)
	fmt.Printf("get(\"foo\", 4) = %q\n", tm.Get("foo", 4))
	fmt.Printf("get(\"foo\", 5) = %q\n", tm.Get("foo", 5))
	fmt.Printf("get(\"foo\", 0) = %q\n", tm.Get("foo", 0))
	tm.Set("foo", "bar3", 7)
	tm.Set("foo", "bar4", 10)
	tm.Set("foo", "bar5", 13)
	tm.Set("foo", "bar6", 16)
	fmt.Printf("get(\"foo\", 12) = %q\n", tm.Get("foo", 12))
}
```

- `store[key].push_back(...)` (or `computeIfAbsent`, `setdefault`, `append`) creates the history on the first write. It adds every entry at the end, so the history stays sorted.
- The first check in `get` returns `""` when the key was never set.
- `floorIdx` starts at −1. On a yes it becomes `mid` and `lo` moves right. On a no only `hi` moves left.
- After the loop, `floorIdx == −1` means every stored time was bigger than the target, so the result is `""`.
- `main` runs the calls from the dry run and prints each result. `get("foo", 5)` returns `"bar2"` and `get("foo", 0)` returns `""`. After the four extra writes, `get("foo", 12)` returns `"bar4"`.

## 7. The Library Shortcut

Most languages already have a binary search. The handiest one is **upper bound**: it returns the position `pos` of the **first entry whose time is > target**.

The floor sits right before that position, at `pos − 1`. If `pos` is 0, no entry is ≤ target and the answer is `""`.

![Times 1, 4 and 7 are ≤ 12. The floor at pos − 1 = 3 has time 10 and bar4. The upper bound pos = 4 has time 13, and time 16 comes after](images/data-structure-design-time-based-key-value-store/11-upper-bound-629faeb3.png)

*Upper bound finds the first time above 12 at pos 4. One step back is the floor.*

This method sits inside the same `TimeMap` class and works on the same `store`. The program below repeats `set` so that it runs on its own.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <iterator>
#include <string>
#include <unordered_map>
#include <vector>
using namespace std;

struct Entry {
    int timestamp;
    string value;
};

class TimeMap {
public:
    unordered_map<string, vector<Entry>> store;

    void set(const string& key, const string& value, int timestamp) {
        store[key].push_back({timestamp, value});
    }

    string getWithLibrary(const string& key, int timestamp) {
        auto it = store.find(key);
        if (it == store.end()) {
            return "";
        }
        const vector<Entry>& history = it->second;
        auto pos = upper_bound(history.begin(), history.end(), timestamp,
                               [](int target, const Entry& e) { return target < e.timestamp; });
        if (pos == history.begin()) {
            return "";
        }
        return prev(pos)->value;
    }
};

int main() {
    TimeMap tm;
    tm.set("foo", "bar1", 1);
    tm.set("foo", "bar2", 4);
    cout << "getWithLibrary(\"foo\", 5) = \"" << tm.getWithLibrary("foo", 5) << "\"" << endl;
    cout << "getWithLibrary(\"foo\", 0) = \"" << tm.getWithLibrary("foo", 0) << "\"" << endl;
    tm.set("foo", "bar3", 7);
    tm.set("foo", "bar4", 10);
    tm.set("foo", "bar5", 13);
    tm.set("foo", "bar6", 16);
    cout << "getWithLibrary(\"foo\", 12) = \"" << tm.getWithLibrary("foo", 12) << "\"" << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        TimeMap tm = new TimeMap();
        tm.set("foo", "bar1", 1);
        tm.set("foo", "bar2", 4);
        System.out.println("getWithLibrary(\"foo\", 5) = \"" + tm.getWithLibrary("foo", 5) + "\"");
        System.out.println("getWithLibrary(\"foo\", 0) = \"" + tm.getWithLibrary("foo", 0) + "\"");
        tm.set("foo", "bar3", 7);
        tm.set("foo", "bar4", 10);
        tm.set("foo", "bar5", 13);
        tm.set("foo", "bar6", 16);
        System.out.println("getWithLibrary(\"foo\", 12) = \"" + tm.getWithLibrary("foo", 12) + "\"");
    }
}

class TimeMap {
    static class Entry {
        int timestamp;
        String value;

        Entry(int timestamp, String value) {
            this.timestamp = timestamp;
            this.value = value;
        }
    }

    Map<String, List<Entry>> store = new HashMap<>();

    void set(String key, String value, int timestamp) {
        store.computeIfAbsent(key, k -> new ArrayList<>()).add(new Entry(timestamp, value));
    }

    String getWithLibrary(String key, int timestamp) {
        List<Entry> history = store.get(key);
        if (history == null) {
            return "";
        }
        int r = Collections.binarySearch(history, new Entry(timestamp, ""), Comparator.comparingInt((Entry e) -> e.timestamp));
        int pos = r >= 0 ? r + 1 : -(r + 1);
        if (pos == 0) {
            return "";
        }
        return history.get(pos - 1).value;
    }
}

```

**python**

```python
import bisect


class TimeMap:
    def __init__(self):
        self.store = {}

    def set(self, key, value, timestamp):
        self.store.setdefault(key, []).append((timestamp, value))

    def get_with_library(self, key, timestamp):
        if key not in self.store:
            return ""
        history = self.store[key]
        pos = bisect.bisect_left(history, (timestamp + 1,))
        if pos == 0:
            return ""
        return history[pos - 1][1]


if __name__ == "__main__":
    tm = TimeMap()
    tm.set("foo", "bar1", 1)
    tm.set("foo", "bar2", 4)
    print('getWithLibrary("foo", 5) = "' + tm.get_with_library("foo", 5) + '"')
    print('getWithLibrary("foo", 0) = "' + tm.get_with_library("foo", 0) + '"')
    tm.set("foo", "bar3", 7)
    tm.set("foo", "bar4", 10)
    tm.set("foo", "bar5", 13)
    tm.set("foo", "bar6", 16)
    print('getWithLibrary("foo", 12) = "' + tm.get_with_library("foo", 12) + '"')
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Entry
{
    public int Timestamp;
    public string Value;

    public Entry(int timestamp, string value)
    {
        Timestamp = timestamp;
        Value = value;
    }
}

public class TimeMap
{
    private readonly Dictionary<string, List<Entry>> store = new Dictionary<string, List<Entry>>();

    public void Set(string key, string value, int timestamp)
    {
        if (!store.TryGetValue(key, out List<Entry> history))
        {
            history = new List<Entry>();
            store[key] = history;
        }
        history.Add(new Entry(timestamp, value));
    }

    public string GetWithLibrary(string key, int timestamp)
    {
        if (!store.TryGetValue(key, out List<Entry> history))
        {
            return "";
        }
        int r = history.BinarySearch(new Entry(timestamp, ""), Comparer<Entry>.Create((a, b) => a.Timestamp.CompareTo(b.Timestamp)));
        int pos = r >= 0 ? r + 1 : -(r + 1);
        if (pos == 0)
        {
            return "";
        }
        return history[pos - 1].Value;
    }
}

public class Program
{
    static void Main()
    {
        TimeMap tm = new TimeMap();
        tm.Set("foo", "bar1", 1);
        tm.Set("foo", "bar2", 4);
        Console.WriteLine("getWithLibrary(\"foo\", 5) = \"" + tm.GetWithLibrary("foo", 5) + "\"");
        Console.WriteLine("getWithLibrary(\"foo\", 0) = \"" + tm.GetWithLibrary("foo", 0) + "\"");
        tm.Set("foo", "bar3", 7);
        tm.Set("foo", "bar4", 10);
        tm.Set("foo", "bar5", 13);
        tm.Set("foo", "bar6", 16);
        Console.WriteLine("getWithLibrary(\"foo\", 12) = \"" + tm.GetWithLibrary("foo", 12) + "\"");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

type Entry struct {
	timestamp int
	value     string
}

type TimeMap struct {
	store map[string][]Entry
}

func Constructor() TimeMap {
	return TimeMap{store: map[string][]Entry{}}
}

func (tm *TimeMap) Set(key string, value string, timestamp int) {
	tm.store[key] = append(tm.store[key], Entry{timestamp, value})
}

func (tm *TimeMap) GetWithLibrary(key string, timestamp int) string {
	history, ok := tm.store[key]
	if !ok {
		return ""
	}
	pos := sort.Search(len(history), func(i int) bool {
		return history[i].timestamp > timestamp
	})
	if pos == 0 {
		return ""
	}
	return history[pos-1].value
}

func main() {
	tm := Constructor()
	tm.Set("foo", "bar1", 1)
	tm.Set("foo", "bar2", 4)
	fmt.Printf("getWithLibrary(\"foo\", 5) = %q\n", tm.GetWithLibrary("foo", 5))
	fmt.Printf("getWithLibrary(\"foo\", 0) = %q\n", tm.GetWithLibrary("foo", 0))
	tm.Set("foo", "bar3", 7)
	tm.Set("foo", "bar4", 10)
	tm.Set("foo", "bar5", 13)
	tm.Set("foo", "bar6", 16)
	fmt.Printf("getWithLibrary(\"foo\", 12) = %q\n", tm.GetWithLibrary("foo", 12))
}
```

- C++ `upper_bound` with a comparison on `timestamp` gives the first entry with time > target. `prev(pos)` is the floor, but only after checking `pos != begin`.
- Go `sort.Search` returns the first index where the condition `timestamp > target` is true, which is the same upper bound.
- Java `Collections.binarySearch` and C# `List.BinarySearch` return the index when the time is stored exactly. Otherwise they return −(insertion point) − 1. An exact hit at r means pos = r + 1. Otherwise pos = −(r + 1), which is the insertion point.
- Python needs `import bisect` at the top. `bisect_left(history, (timestamp + 1,))` works because the one item tuple `(timestamp + 1,)` sorts after every entry with time ≤ target and before every entry with a bigger time.

> **Note:** Never step back from `pos` without checking `pos == 0` first. In C++ moving before `begin()` is undefined behaviour. In the other languages index −1 crashes or wraps around.

## 8. Time and Space Complexity

Here n is the number of writes for one key and m is the total number of `set` calls over all keys.

| Operation | Time | Space | Why |
|---|---|---|---|
| set | O(1) amortized | O(1) per call | Hash lookup plus one append at the end |
| get, naive scan | O(n) | O(1) | May check every entry of the key |
| get, binary search | O(log n) | O(1) | Halves the search range each step |
| Storage for all keys | no extra work | O(m) | One entry kept for every set call |

`set` does one hash lookup in O(1) on average and one append in O(1) amortized. Nothing is sorted or shifted.

`get` depends only on the history of that one key, not on the size of the whole store. A history of 1,000,000 entries needs at most about 20 checks.

Space is O(m) because every `set` adds one entry and nothing is ever removed. Hash lookups also read the key string, so very long keys add a cost proportional to the key length.

## 9. Common Mistakes

These are the bugs beginners hit most often in this problem.

- **Scanning the history with a loop.** It is correct but O(n) per read and misses what the problem tests. Fix: binary search, since the history is sorted.
- **Returning as soon as a time ≤ target is found.** That gives some valid entry, not the latest one. Fix: save `mid` in `floorIdx` and keep searching right.
- **Looking for an exact or closest time.** `get("foo", 100)` with times 1 and 4 must return the value at 4. Fix: always look for the largest time ≤ target.
- **Forgetting the empty string cases.** An unknown key and a target smaller than every stored time both return `""`. Fix: check the key first and check `floorIdx == −1` at the end.
- **Stepping back from upper bound without a check.** When `pos` is 0 there is no floor. Fix: test `pos == 0` before using `pos − 1`.
- **Sorting the history on every get.** It is already sorted, so sorting wastes O(n log n) per read. Fix: trust the strictly increasing timestamps.

## 10. When To Use It

Look for these signals in the problem statement.

- Each key or object has a **history** of values that change over time.
- A read asks for the value **at or before** a given time or version, not only the latest one.
- Times or versions for a key arrive in increasing order, so appending keeps them sorted.
- Many reads happen on long histories, so an O(n) scan per read is too slow.

![Decision chart. If the question asks for the latest value at or before a time and times per key arrive in increasing order, use a hash map of lists with a floor binary search. If times can arrive out of order, use a hash map of sorted maps with a floor lookup](images/data-structure-design-time-based-key-value-store/12-when-to-use-40cee420.png)

*Sorted arrival means lists plus binary search. Otherwise use a sorted map per key.*

If times can arrive out of order, keep a sorted map per key instead. Java has `TreeMap.floorEntry` and C++ has `map::upper_bound`. Each `set` then costs O(log n).

### Classic Problems

- Time Based Key Value Store, LeetCode 981 (this exact problem)
- Snapshot Array, LeetCode 1146 (floor search on each index's snapshot history)
- Online Election, LeetCode 911 (floor search on vote times)
- Version lookups such as "the value of a setting at commit time T" in system design questions

## 11. Key Takeaways

- A Time Based Key Value Store keeps every write as `(timestamp, value)` and answers "what was the value at time T".
- Strictly increasing timestamps mean each key's history is sorted just by appending, so `set` is O(1) amortized.
- `get` is a floor query: the largest stored time that is ≤ the target.
- Floor binary search: on a yes save `mid` and go right. On a no go left. The last saved index is the answer, and −1 means `""`.
- With a library, find the upper bound `pos`. Check that `pos != 0`, then return entry `pos − 1`.
- `get` costs O(log n) for a key with n writes. The store uses O(m) space for m writes.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Time Based Key-Value Store](https://leetcode.com/problems/time-based-key-value-store/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/time-based-key-value-store.md) |
