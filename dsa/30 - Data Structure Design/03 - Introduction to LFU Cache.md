# Introduction to LFU Cache

*Data Structure Design › LFU Cache*

> Learn how LFU cache combines frequency buckets of doubly linked lists with a running minimum frequency pointer to achieve O(1) get and put

Source: https://algorithmxlr8.io/dsa-topic/data-structure-design-lfu-cache

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/data-structure-design-lfu-cache-2c5fd623f82f3797cb28.mp4)

[![Video lesson](images/data-structure-design-lfu-cache/video-poster.webp)](https://media.algorithmxlr8.io/dsa/data-structure-design-lfu-cache-2c5fd623f82f3797cb28.mp4)

## Introduction

An **LFU cache** (Least Frequently Used cache) is a key value store with a fixed size. When it is full and a new key arrives, it throws out the key that has been used the **fewest times**.

Think of the home screen of your phone. It has room for only a few apps. When a new app needs a spot, you move out the app you open least often, not the one you opened longest ago.

LFU Cache is LeetCode 460, a Hard design question that big companies ask often. Both `get` and `put` must run in **O(1)** time. That needs a clever mix of hash maps and linked lists.

By the end you will be able to build an LFU cache with O(1) calls and explain how it differs from an LRU cache.

![A full cache of size 2 gets put(3, 3). Key 1 was used 2 times and stays. Key 2 was used once and is evicted. Key 3 takes the free slot](images/data-structure-design-lfu-cache/01-overview-e4ef8a21.png)

*When the cache is full, the key used the fewest times leaves.*

## 1. The Problem It Solves

We need a cache with a fixed **capacity**, the largest number of keys it can hold. It supports two operations.

- `get(key)` returns the value of the key, or -1 if the key is not in the cache.
- `put(key, value)` sets the value of the key. If the key is new and the cache is full, it first removes one key to make room.

Removing a key to make room is called **eviction**. LFU evicts the key with the smallest **frequency**, the number of times the key has been used.

The `put` that adds a key counts as its first use. Every later `get` or `put` on that key adds 1. A `get` on a missing key changes nothing.

Two keys can have the same smallest frequency. This is called a **tie**, and time breaks it. We evict the key whose last use is the oldest, the **least recently used** one among them.

### The Naive Way

Store each key with its value, its count and the time of its last use. To evict, look at every key and pick the smallest count. The oldest time breaks a tie.

Say the cache holds 5 keys with counts 2, 1, 3, 1 and 2. The scan checks all 5 keys and finds two keys with count 1. They are key 2 and key 4. Key 2 was used longer ago, so key 2 is evicted.

![Five keys with counts 2, 1, 3, 1 and 2. Keys 2 and 4 have count 1. Key 2 is older, so key 2 is evicted](images/data-structure-design-lfu-cache/02-naive-scan-7e55cfbb.png)

*The naive way checks every key before each eviction.*

### Why the Naive Way Is Slow

A hash map makes `get` and the count update fast, but every eviction scans all n keys. That is **O(n)** per eviction.

Keeping the keys sorted by count and time in a heap or a balanced tree brings this down to O(log n) per operation. That is better, but still not O(1).

A real cache may hold a million keys and serve millions of requests. The goal is O(1) for both `get` and `put`.

## 2. The Core Idea

Do not keep one big order of all keys. Group the keys by frequency instead. Each group is called a **bucket**. Bucket 1 holds every key used once. Bucket 2 holds every key used twice, bucket 3 every key used three times and so on.

Inside a bucket the keys stay in the order of their last use. The **front** holds the oldest key and the **back** holds the newest one.

![Bucket freq 1 holds key 2 and then key 4. Bucket freq 2 holds key 1 and then key 5. Bucket freq 3 holds key 3. minFreq is 1, so key 2 is evicted](images/data-structure-design-lfu-cache/03-buckets-d23894f6.png)

*The same 5 keys grouped by frequency, oldest key at the front of each bucket.*

Now eviction needs no scan. Go to the bucket with the smallest frequency and take the key at its front.

The smallest frequency that has at least one key is kept in a single number called **`minFreq`**. Here `minFreq` = 1 and the front of bucket 1 is key 2. That is the same key the scan found.

> 💡 **Evict the front key of bucket `minFreq`.** The frequency picks the bucket, and the order inside the bucket breaks the tie.

Why is this always correct? Every key with the smallest count sits in bucket `minFreq`. No other bucket holds such a key. Inside that bucket the keys are in order of last use, so the front key is the least recently used of them.

When a key is used, its frequency grows by exactly 1. So it moves from bucket f to the back of bucket f + 1. Taking a key out of one linked list and adding it to another is O(1).

## 3. How It Works

The cache keeps three pieces of state and updates them together on every call.

- **`keyMap`**: a hash map from each key to its **node**. A node stores the `value`, the frequency `freq` and the place of the key inside its bucket.
- **`freqMap`**: a hash map from a frequency to its bucket. Each bucket is a **doubly linked list** of keys. In such a list every element links to both neighbours. So any element can be removed in O(1) once we know where it is.
- **`minFreq`**: the smallest frequency that has a non empty bucket.

![keyMap gives node.freq, which leads into freqMap. minFreq picks a bucket in freqMap. The front of that bucket is the key to evict](images/data-structure-design-lfu-cache/04-structures-b6d4f184.png)

*keyMap finds the bucket of a key. minFreq finds the bucket to evict from.*

So `keyMap` tells us where a key is and how often it was used. `freqMap` tells us which keys share a frequency and in what order. `minFreq` tells us which bucket to evict from.

### How minFreq Changes

`minFreq` changes in only two cases. Both are O(1) to detect.

- A new key is added. Its frequency is 1, which is the smallest possible. So `minFreq` becomes 1.
- A key in bucket f is used and moves to bucket f + 1. If bucket f is now empty and f was `minFreq`, then `minFreq` becomes f + 1.

In the second case the new value is always f + 1, never a bigger jump. No key had a frequency below f, and bucket f is now empty. The moved key sits in bucket f + 1, so that bucket is not empty.

> **Note:** `minFreq` never has to search downward. It only goes up by 1 during a move or resets to 1 when a new key arrives.

## 4. Get, Put and Eviction

Each use of a key runs the same helper, which we call `touch`. It moves the key one bucket up. We call this a **bump**.

### The Bump in Four Steps

- Step 1: read the old frequency f and remove the key from bucket f.
- Step 2: if bucket f is now empty, delete it from `freqMap`. If f also equals `minFreq`, add 1 to `minFreq`.
- Step 3: set the frequency of the key to f + 1.
- Step 4: add the key at the back of bucket f + 1. Create that bucket if it does not exist yet. The back is the right place because the key was just used.

![Four steps. Remove the key from bucket f. If bucket f is empty and f equals minFreq, add 1 to minFreq. Set freq to f + 1. Add the key at the back of bucket f + 1](images/data-structure-design-lfu-cache/05-bump-steps-20c083d0.png)

*A bump moves a key from bucket f to the back of bucket f + 1.*

Steps 1 and 2 must use the old frequency. If you add 1 first, you look for the key in bucket f + 1. That is the wrong bucket.

### The get Operation

If the key is not in `keyMap`, return -1. Otherwise bump the key and return its value.

### The put Operation

- If the key already exists, set its new value and bump it. Changing a value is also a use.
- If the key is new and the cache is full, evict first. Remove the front key of bucket `minFreq` from that bucket and from `keyMap`.
- Add the new key at the back of bucket 1 with frequency 1. Then set `minFreq` = 1.

![If the key is in keyMap, set the new value and bump it. If not and the cache is full, evict the front key of bucket minFreq. Then add the key at the back of bucket 1 and set minFreq to 1](images/data-structure-design-lfu-cache/06-put-flow-e47d46b7.png)

*put either updates and bumps a key, or evicts when full and adds a new key.*

> 💡 **Evict first, then insert the new key and set `minFreq` = 1.** If you insert first, the new key may be evicted by its own `put`.

Capacity 0 is a special case. The cache can hold nothing, so `put` does nothing and every `get` returns -1.

## 5. Step by Step Example

We run the LeetCode example with `capacity = 2`. The 10 calls are `put(1, 1), put(2, 2), get(1), put(3, 3), get(2), get(3), put(4, 4), get(1), get(3), get(4)`.

Buckets are written front to back, so the oldest key comes first. For example, f1: [1, 2] means bucket 1 holds key 1 and then key 2.

### Fill the Cache

put(1, 1) adds key 1 to bucket 1. put(2, 2) adds key 2 at the back of bucket 1. Now the buckets are f1: [1, 2]. The cache is full and `minFreq` = 1.

![Bucket freq 1 holds key 1 (oldest) and then key 2 (newest). The cache is full with 2 keys and minFreq is 1](images/data-structure-design-lfu-cache/07-start-bf49b604.png)

*After two puts both keys sit in bucket 1.*

### get(1) Bumps Key 1

Key 1 is found, so get(1) returns 1. It bumps key 1 from bucket 1 to bucket 2. Bucket 1 still holds key 2, so it is not empty and `minFreq` stays 1.

![Bucket freq 1 holds key 2. Bucket freq 2 holds key 1, which moved up. get(1) returns 1 and minFreq stays 1](images/data-structure-design-lfu-cache/08-after-get-1-cb7a6b53.png)

*Key 1 moves up and key 2 keeps bucket 1 alive.*

### Adding Key 3 Evicts Key 2

Key 3 is new and the cache is full. The front of bucket `minFreq` = 1 is key 2, so key 2 is evicted. Key 3 joins bucket 1 and `minFreq` = 1. Key 1 was used twice, so it is safe.

![Key 2 is evicted from bucket freq 1 and key 3 enters bucket freq 1. Key 1 stays in bucket freq 2. minFreq is 1](images/data-structure-design-lfu-cache/09-put-3-evicts-2-021f9008.png)

*The least used key, key 2, leaves to make room for key 3.*

get(2) now returns -1 because key 2 is gone. A miss changes nothing.

### get(3) Raises minFreq

get(3) returns 3 and bumps key 3 to the back of bucket 2. It now sits after key 1. Bucket 1 is empty and 1 was `minFreq`, so `minFreq` becomes 2.

![Bucket freq 1 is empty. Bucket freq 2 holds key 1 (oldest) and then key 3 (moved up). minFreq becomes 2](images/data-structure-design-lfu-cache/10-get-3-minfreq-2-c4a38ff6.png)

*Bucket 1 empties, so minFreq moves up to 2.*

### Adding Key 4 Breaks a Tie

Key 4 is new and the cache is full. Keys 1 and 3 both have frequency 2, so there is a tie. The front of bucket `minFreq` = 2 is key 1. It was used longer ago, so key 1 is evicted.

Key 4 joins bucket 1 and `minFreq` = 1. Then get(1) returns -1 because key 1 is gone.

![Key 1 is the oldest key in bucket freq 2 and is evicted. Key 4 enters bucket freq 1. Key 3 stays in bucket freq 2. minFreq is 1](images/data-structure-design-lfu-cache/11-put-4-tie-4770aeaa.png)

*In the tie at frequency 2 the older key, key 1, is evicted.*

### get(3) Again

get(3) returns 3 and bumps key 3 from bucket 2 to bucket 3. Bucket 2 is now empty, but 2 is not `minFreq` because key 4 is still in bucket 1. So `minFreq` stays 1.

![Bucket freq 1 holds key 4. Bucket freq 2 is empty. Bucket freq 3 holds key 3. minFreq stays 1](images/data-structure-design-lfu-cache/12-get-3-again-0de55b2e.png)

*An empty bucket moves minFreq only when it was the minFreq bucket.*

### get(4) Ends the Run

get(4) returns 4 and bumps key 4 to bucket 2. Bucket 1 is now empty and 1 was `minFreq`, so `minFreq` = 2.

![Bucket freq 1 is empty. Bucket freq 2 holds key 4 and bucket freq 3 holds key 3. get(4) returns 4 and minFreq becomes 2](images/data-structure-design-lfu-cache/13-final-e5a4ee72.png)

*At the end key 4 is in bucket 2, key 3 is in bucket 3 and minFreq is 2.*

| Call | Operation | Returns | Buckets after | minFreq | What happened |
|---|---|---|---|---|---|
| 1 | put(1, 1) | nothing | f1: [1] | 1 | New key |
| 2 | put(2, 2) | nothing | f1: [1, 2] | 1 | New key. The cache is now full |
| 3 | get(1) | 1 | f1: [2], f2: [1] | 1 | Bump. Bucket 1 is not empty |
| 4 | put(3, 3) | nothing | f1: [3], f2: [1] | 1 | Evict key 2 |
| 5 | get(2) | -1 | f1: [3], f2: [1] | 1 | Miss |
| 6 | get(3) | 3 | f2: [1, 3] | 2 | Bucket 1 empties |
| 7 | put(4, 4) | nothing | f1: [4], f2: [3] | 1 | Tie. Evict key 1 |
| 8 | get(1) | -1 | f1: [4], f2: [3] | 1 | Miss |
| 9 | get(3) | 3 | f1: [4], f3: [3] | 1 | Bucket 2 empties but 2 ≠ minFreq |
| 10 | get(4) | 4 | f2: [4], f3: [3] | 2 | Bucket 1 empties |

The gets return **1, -1, 3, -1, 3, 4**. This is exactly the output LeetCode expects, and the code below prints the same.

## 6. Code Implementation

`LFUCache` stores up to `capacity` keys. `get` returns the value of a key or -1. `put` adds or updates a key. The private helper `touch` does the four step bump, and `main` runs the LeetCode example.

All five versions keep the same order. The front of a bucket is the oldest key and new or bumped keys go to the back. C++, Go and C# store the place of the key in its list inside the node. Java uses a `LinkedHashSet` and Python an `OrderedDict`. Each is a hash map and a linked list in one, so it also removes any key in O(1).

C# uses PascalCase method names and Python uses snake_case names. Go builds the cache with `NewLFUCache`.

**cpp**

```cpp
#include <iostream>
#include <iterator>
#include <list>
#include <unordered_map>
using namespace std;

class LFUCache {
    struct Node {
        int value;
        int freq;
        list<int>::iterator pos;
    };

    int capacity;
    int minFreq;
    unordered_map<int, Node> keyMap;
    unordered_map<int, list<int>> freqMap;

    void touch(int key) {
        Node& node = keyMap[key];
        int oldFreq = node.freq;
        list<int>& oldBucket = freqMap[oldFreq];
        oldBucket.erase(node.pos);
        if (oldBucket.empty()) {
            freqMap.erase(oldFreq);
            if (minFreq == oldFreq) {
                minFreq++;
            }
        }
        node.freq++;
        list<int>& newBucket = freqMap[node.freq];
        newBucket.push_back(key);
        node.pos = prev(newBucket.end());
    }

public:
    LFUCache(int capacity) : capacity(capacity), minFreq(0) {}

    int get(int key) {
        auto found = keyMap.find(key);
        if (found == keyMap.end()) {
            return -1;
        }
        touch(key);
        return found->second.value;
    }

    void put(int key, int value) {
        if (capacity <= 0) {
            return;
        }
        auto found = keyMap.find(key);
        if (found != keyMap.end()) {
            found->second.value = value;
            touch(key);
            return;
        }
        if ((int)keyMap.size() == capacity) {
            list<int>& bucket = freqMap[minFreq];
            int evictKey = bucket.front();
            bucket.pop_front();
            if (bucket.empty()) {
                freqMap.erase(minFreq);
            }
            keyMap.erase(evictKey);
        }
        list<int>& firstBucket = freqMap[1];
        firstBucket.push_back(key);
        keyMap[key] = {value, 1, prev(firstBucket.end())};
        minFreq = 1;
    }
};

int main() {
    LFUCache cache(2);
    cache.put(1, 1);
    cache.put(2, 2);
    cout << cache.get(1) << " ";
    cache.put(3, 3);
    cout << cache.get(2) << " ";
    cout << cache.get(3) << " ";
    cache.put(4, 4);
    cout << cache.get(1) << " ";
    cout << cache.get(3) << " ";
    cout << cache.get(4) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        LFUCache cache = new LFUCache(2);
        cache.put(1, 1);
        cache.put(2, 2);
        System.out.print(cache.get(1) + " ");
        cache.put(3, 3);
        System.out.print(cache.get(2) + " ");
        System.out.print(cache.get(3) + " ");
        cache.put(4, 4);
        System.out.print(cache.get(1) + " ");
        System.out.print(cache.get(3) + " ");
        System.out.println(cache.get(4));
    }
}

class LFUCache {
    static class Node {
        int value;
        int freq;

        Node(int value, int freq) {
            this.value = value;
            this.freq = freq;
        }
    }

    int capacity;
    int minFreq;
    Map<Integer, Node> keyMap = new HashMap<>();
    Map<Integer, LinkedHashSet<Integer>> freqMap = new HashMap<>();

    LFUCache(int capacity) {
        this.capacity = capacity;
        this.minFreq = 0;
    }

    int get(int key) {
        Node node = keyMap.get(key);
        if (node == null) {
            return -1;
        }
        touch(key);
        return node.value;
    }

    void put(int key, int value) {
        if (capacity <= 0) {
            return;
        }
        Node node = keyMap.get(key);
        if (node != null) {
            node.value = value;
            touch(key);
            return;
        }
        if (keyMap.size() == capacity) {
            LinkedHashSet<Integer> bucket = freqMap.get(minFreq);
            int evictKey = bucket.iterator().next();
            bucket.remove(evictKey);
            if (bucket.isEmpty()) {
                freqMap.remove(minFreq);
            }
            keyMap.remove(evictKey);
        }
        freqMap.computeIfAbsent(1, f -> new LinkedHashSet<>()).add(key);
        keyMap.put(key, new Node(value, 1));
        minFreq = 1;
    }

    void touch(int key) {
        Node node = keyMap.get(key);
        int oldFreq = node.freq;
        LinkedHashSet<Integer> oldBucket = freqMap.get(oldFreq);
        oldBucket.remove(key);
        if (oldBucket.isEmpty()) {
            freqMap.remove(oldFreq);
            if (minFreq == oldFreq) {
                minFreq++;
            }
        }
        node.freq++;
        freqMap.computeIfAbsent(node.freq, f -> new LinkedHashSet<>()).add(key);
    }
}

```

**python**

```python
from collections import OrderedDict


class Node:
    def __init__(self, value, freq):
        self.value = value
        self.freq = freq


class LFUCache:
    def __init__(self, capacity):
        self.capacity = capacity
        self.min_freq = 0
        self.key_map = {}
        self.freq_map = {}

    def get(self, key):
        node = self.key_map.get(key)
        if node is None:
            return -1
        self._touch(key)
        return node.value

    def put(self, key, value):
        if self.capacity <= 0:
            return
        node = self.key_map.get(key)
        if node is not None:
            node.value = value
            self._touch(key)
            return
        if len(self.key_map) == self.capacity:
            bucket = self.freq_map[self.min_freq]
            evict_key, _ = bucket.popitem(last=False)
            if not bucket:
                del self.freq_map[self.min_freq]
            del self.key_map[evict_key]
        self.freq_map.setdefault(1, OrderedDict())[key] = None
        self.key_map[key] = Node(value, 1)
        self.min_freq = 1

    def _touch(self, key):
        node = self.key_map[key]
        old_freq = node.freq
        old_bucket = self.freq_map[old_freq]
        del old_bucket[key]
        if not old_bucket:
            del self.freq_map[old_freq]
            if self.min_freq == old_freq:
                self.min_freq += 1
        node.freq += 1
        self.freq_map.setdefault(node.freq, OrderedDict())[key] = None


if __name__ == "__main__":
    cache = LFUCache(2)
    results = []
    cache.put(1, 1)
    cache.put(2, 2)
    results.append(cache.get(1))
    cache.put(3, 3)
    results.append(cache.get(2))
    results.append(cache.get(3))
    cache.put(4, 4)
    results.append(cache.get(1))
    results.append(cache.get(3))
    results.append(cache.get(4))
    print(*results)
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class LFUCache
{
    class Node
    {
        public int Value;
        public int Freq;
        public LinkedListNode<int> Pos;
    }

    private int capacity;
    private int minFreq;
    private Dictionary<int, Node> keyMap = new Dictionary<int, Node>();
    private Dictionary<int, LinkedList<int>> freqMap = new Dictionary<int, LinkedList<int>>();

    public LFUCache(int capacity)
    {
        this.capacity = capacity;
        minFreq = 0;
    }

    public int Get(int key)
    {
        if (!keyMap.TryGetValue(key, out Node node))
        {
            return -1;
        }
        Touch(key);
        return node.Value;
    }

    public void Put(int key, int value)
    {
        if (capacity <= 0)
        {
            return;
        }
        if (keyMap.TryGetValue(key, out Node node))
        {
            node.Value = value;
            Touch(key);
            return;
        }
        if (keyMap.Count == capacity)
        {
            LinkedList<int> bucket = freqMap[minFreq];
            int evictKey = bucket.First.Value;
            bucket.RemoveFirst();
            if (bucket.Count == 0)
            {
                freqMap.Remove(minFreq);
            }
            keyMap.Remove(evictKey);
        }
        if (!freqMap.ContainsKey(1))
        {
            freqMap[1] = new LinkedList<int>();
        }
        keyMap[key] = new Node { Value = value, Freq = 1, Pos = freqMap[1].AddLast(key) };
        minFreq = 1;
    }

    private void Touch(int key)
    {
        Node node = keyMap[key];
        int oldFreq = node.Freq;
        LinkedList<int> oldBucket = freqMap[oldFreq];
        oldBucket.Remove(node.Pos);
        if (oldBucket.Count == 0)
        {
            freqMap.Remove(oldFreq);
            if (minFreq == oldFreq)
            {
                minFreq++;
            }
        }
        node.Freq++;
        if (!freqMap.ContainsKey(node.Freq))
        {
            freqMap[node.Freq] = new LinkedList<int>();
        }
        node.Pos = freqMap[node.Freq].AddLast(key);
    }
}

class Program
{
    static void Main()
    {
        LFUCache cache = new LFUCache(2);
        cache.Put(1, 1);
        cache.Put(2, 2);
        Console.Write(cache.Get(1) + " ");
        cache.Put(3, 3);
        Console.Write(cache.Get(2) + " ");
        Console.Write(cache.Get(3) + " ");
        cache.Put(4, 4);
        Console.Write(cache.Get(1) + " ");
        Console.Write(cache.Get(3) + " ");
        Console.WriteLine(cache.Get(4));
    }
}
```

**go**

```go
package main

import (
	"container/list"
	"fmt"
)

type Node struct {
	value int
	freq  int
	pos   *list.Element
}

type LFUCache struct {
	capacity int
	minFreq  int
	keyMap   map[int]*Node
	freqMap  map[int]*list.List
}

func NewLFUCache(capacity int) *LFUCache {
	return &LFUCache{
		capacity: capacity,
		minFreq:  0,
		keyMap:   make(map[int]*Node),
		freqMap:  make(map[int]*list.List),
	}
}

func (c *LFUCache) Get(key int) int {
	node, ok := c.keyMap[key]
	if !ok {
		return -1
	}
	c.touch(key)
	return node.value
}

func (c *LFUCache) Put(key int, value int) {
	if c.capacity <= 0 {
		return
	}
	if node, ok := c.keyMap[key]; ok {
		node.value = value
		c.touch(key)
		return
	}
	if len(c.keyMap) == c.capacity {
		bucket := c.freqMap[c.minFreq]
		oldest := bucket.Front()
		evictKey := oldest.Value.(int)
		bucket.Remove(oldest)
		if bucket.Len() == 0 {
			delete(c.freqMap, c.minFreq)
		}
		delete(c.keyMap, evictKey)
	}
	if c.freqMap[1] == nil {
		c.freqMap[1] = list.New()
	}
	c.keyMap[key] = &Node{value: value, freq: 1, pos: c.freqMap[1].PushBack(key)}
	c.minFreq = 1
}

func (c *LFUCache) touch(key int) {
	node := c.keyMap[key]
	oldFreq := node.freq
	oldBucket := c.freqMap[oldFreq]
	oldBucket.Remove(node.pos)
	if oldBucket.Len() == 0 {
		delete(c.freqMap, oldFreq)
		if c.minFreq == oldFreq {
			c.minFreq++
		}
	}
	node.freq++
	if c.freqMap[node.freq] == nil {
		c.freqMap[node.freq] = list.New()
	}
	node.pos = c.freqMap[node.freq].PushBack(key)
}

func main() {
	cache := NewLFUCache(2)
	cache.Put(1, 1)
	cache.Put(2, 2)
	fmt.Print(cache.Get(1), " ")
	cache.Put(3, 3)
	fmt.Print(cache.Get(2), " ")
	fmt.Print(cache.Get(3), " ")
	cache.Put(4, 4)
	fmt.Print(cache.Get(1), " ")
	fmt.Print(cache.Get(3), " ")
	fmt.Println(cache.Get(4))
}
```

- `touch` reads `oldFreq` and removes the key from that bucket. Only then does it add 1 to `freq`, so it always works on the right bucket.
- When the old bucket becomes empty, it is deleted from `freqMap`. `minFreq` goes up by 1 only if that bucket was the minimum.
- `touch` adds the key at the back of the new bucket: `push_back` in C++, `add` in Java, a new entry in the Python `OrderedDict`, `PushBack` in Go and `AddLast` in C#.
- Eviction takes the front of bucket `minFreq` with `front()`, `iterator().next()`, `popitem(last=False)`, `Front()` or `First`. It deletes the bucket if it becomes empty.
- A new key always goes into bucket 1 and sets `minFreq = 1`. Eviction runs before this, so a new key never evicts itself.
- C++ keeps a list iterator `pos` in each node, so `erase` removes the key in O(1) without walking the list. Go and C# keep the list element the same way.
- `main` prints 1 -1 3 -1 3 4 for the LeetCode example. Two more cases are good to test. With capacity 0, get(1) after put(1, 1) returns -1. With capacity 2 the calls `put(1, 1), put(2, 2), put(1, 10), put(3, 3)` evict key 2. After that get(1) returns 10.

## 7. LFU vs LRU

An **LRU cache** (Least Recently Used cache) evicts the key whose last use is the oldest. It looks only at time, never at how many times a key was used.

LFU looks at counts first and uses time only to break a tie. So every bucket in an LFU cache is a small LRU list.

| Point | LRU cache | LFU cache |
|---|---|---|
| Evicts | The key unused for the longest time | The key used the fewest times, oldest first on a tie |
| State | One hash map and one linked list | Two hash maps, a list per frequency and minFreq |
| Work per call | Move one node to the newest end | Move a key up one bucket and update minFreq |
| Time per call | O(1) | O(1) |
| Good for | Recent items come back soon, like browser history | A steady set of hot items, like popular pages |
| LeetCode | 146 (Medium) | 460 (Hard) |

Pure LFU has a known weakness. A key that was very popular long ago keeps its high count, so it may never be evicted even after nobody uses it.

Real systems fix this with **aging**. They lower all counts from time to time, for example by halving them. Old popularity then fades.

> **Note:** After you code LFU, a common interview follow up asks about keys that were popular long ago. What happens to them, and how would you fix it? Aging is the answer.

## 8. Time and Space Complexity

Every call does a fixed number of hash map lookups and linked list changes. None of them depends on how many keys the cache holds.

| Operation | Time | Space | Why |
|---|---|---|---|
| Naive scan eviction | O(n) | O(1) | Checks every key |
| Heap or tree eviction | O(log n) | O(1) | Keeps keys sorted by count and time |
| get(key) | O(1) | O(1) | One keyMap lookup and one bump |
| put on an existing key | O(1) | O(1) | Set the value and one bump |
| put on a new key (not full) | O(1) | O(1) | Add to bucket 1, set minFreq |
| put on a new key (full) | O(1) | O(1) | Take the front of bucket minFreq and then add |

The Space column is the extra space of one call. The cache itself uses **O(capacity)** space.

`keyMap` holds at most capacity nodes. Each key sits in exactly one bucket, so all buckets together hold at most capacity keys.

Hash map operations are O(1) on average. So these bounds are average case. The same is true for an LRU cache.

LFU does a bit more work per call than LRU because it touches two hash maps and two lists. Both still stay O(1).

## 9. Common Mistakes

These are the bugs beginners hit most often in an LFU cache.

- **Adding 1 to freq before removing the key.** The code then looks in bucket f + 1 instead of bucket f. Fix: read the old frequency, remove the key, then add 1.
- **Forgetting to raise minFreq.** If the last key leaves bucket `minFreq` and `minFreq` stays, the next eviction finds an empty bucket. Fix: when the old bucket empties and it was the `minFreq` bucket, add 1.
- **Forgetting to reset minFreq to 1.** In the dry run `minFreq` was 2 before put(4, 4). After adding key 4 it must be 1. Fix: every new key sets `minFreq = 1`.
- **Breaking ties the wrong way.** If one part of the code adds keys at one end and another part adds them at the other end, the order gets mixed up. Then a tie evicts the newest key. Fix: always add at the back and always evict from the front.
- **Inserting before evicting.** The new key then sits in the full cache and can be evicted by its own put. Fix: evict first, then add the new key.
- **Ignoring capacity 0 and empty buckets.** With capacity 0 the eviction code reads a bucket that does not exist and crashes. Fix: return at once when capacity is 0. Delete a bucket from `freqMap` as soon as it becomes empty.

## 10. When To Use It

Look for these signals in the problem statement.

- A store with a fixed capacity that must **evict** something when it is full.
- The rule removes the item used the **fewest times**, often with "least recently used" as the tie breaker.
- Both operations must run in **O(1)** time.
- Items are grouped by a count that grows by 1 at a time. The smallest or largest group must be found fast.

![A decision chart. Does a fixed size store have to throw keys out? If not, use a plain hash map. If eviction is by how often a key is used, use an LFU cache. If it is by last use, use an LRU cache](images/data-structure-design-lfu-cache/14-when-to-use-d1f27a24.png)

*Count based eviction points to LFU. Time based eviction points to LRU.*

### Classic Problems

- LFU Cache, LeetCode 460 (the example above)
- LRU Cache, LeetCode 146 (the simpler time based cache)
- Maximum Frequency Stack, LeetCode 895 (one stack per frequency, like the buckets here)
- All O'one Data Structure, LeetCode 432 (frequency buckets with both the min and the max count)
- Insert Delete GetRandom O(1), LeetCode 380 (a hash map paired with a second structure for O(1) calls)

## 11. Key Takeaways

- An LFU cache evicts the key used the fewest times, and on a tie the least recently used of those keys.
- Keys are grouped into buckets by frequency. Each bucket is a doubly linked list with the oldest key at the front.
- Three pieces of state work together: `keyMap` (key → node), `freqMap` (frequency → bucket) and `minFreq`.
- A bump removes the key from bucket f. If that bucket emptied and was the minimum, `minFreq` goes up by 1. Then the key goes to the back of bucket f + 1.
- A new key goes into bucket 1 and sets `minFreq` = 1. This always happens after any eviction.
- Eviction takes the front of bucket `minFreq`, so `get` and `put` both run in O(1) time with O(capacity) space.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [LFU Cache](https://leetcode.com/problems/lfu-cache/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/lfu-cache.md) |
