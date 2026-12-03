# LRU Cache

*Low Level Design Interview Practice › Classic Machine Coding*

Difficulty: **N/A** · Asked: **High** · Companies: Amazon, Google, Meta, Microsoft

Source: https://algorithmxlr8.io/lld-problems/lru-cache

## Content

## 1. Problem Statement

Design an **LRU (Least Recently Used) Cache** with a fixed capacity, supporting get and put operations that both run in O(1) time. When the cache is full and a new key needs to be inserted, the least recently used entry must be evicted first.- **Actors:** application code reading and writing cached values, a monitoring system observing evictions.
- **Scope:** a single, in-process cache instance with a fixed maximum capacity.
- **Goal:** guarantee O(1) get and put, and guarantee the evicted entry is always the true least recently used one.

The one rule this entire system exists to enforce: **every get or put must run in constant time, and eviction must always remove the entry that was used longest ago.** Everything else in the design serves that guarantee.

---

## 2. Functional Requirements

1. get(key) shall return the value for a key if present, and mark that key as most recently used.
2. put(key, value) shall insert or update a key, and mark it as most recently used.
3. When put() is called on a full cache with a new key, the least recently used entry shall be evicted first.
4. The system shall support registering listeners that are notified whenever an entry is evicted.
5. The system shall report its current size at any time.

---

## 3. Non-Functional Requirements

![](../images/lru-cache/1784891391881-904045965.png)

- **Speed:** both get() and put() must run in O(1) time, regardless of how many entries the cache holds.
- **Bounded memory:** the cache must never hold more entries than its configured capacity.
- **Correctness:** the evicted entry must always be the genuinely least recently used one, never an approximation.
- **Extensibility:** it should be possible to swap in a different eviction rule (e.g. least frequently used) without rewriting the cache’s core get/put logic.
- **Thread Safety:** concurrent get and put calls from different threads must never corrupt the internal linked list.

---

## 4. Clarifying Questions

1. Should the cache be thread-safe, or is it used from a single thread only? Assume thread safety is required unless stated otherwise.
2. What should get() return for a missing key, null/None, or should it throw?
3. Is there a maximum key or value size to worry about, or can we assume both fit comfortably in memory?
4. Should updating an existing key’s value also count as "using" it, moving it to most recently used?
5. Do we need to support cache-wide operations like clear() or iterating all entries in usage order?

---

## 5. Assumptions & Constraints

- Capacity is fixed at construction time and does not change afterward.
- A get() on a missing key returns null (Java), None (Python), or an empty optional (C++), it does not throw.
- Updating an existing key via put() counts as a use, and moves that key to most recently used, matching the standard interview specification.
- The cache is a single in-process instance, not distributed across machines.
- Persistence is out of scope for the core cache; a database design is still covered separately for eviction auditing.

---

## 6. Core Entities

![](../images/lru-cache/1784891393351-180121769.png)

- **Node:** one doubly linked list node holding a key, a value, and pointers to its neighbors.
- **HashMap (key to Node):** gives O(1) lookup straight to the node for any key.
- **Doubly linked list:** keeps every node ordered by recency, most recently used at the head, least at the tail.
- **CacheEvictionListener:** anything that wants to react when an entry is evicted.
- **LRUCache:** the facade tying the HashMap, linked list, and listeners together behind a simple get/put interface.

---

## 7. Relationships Between Entities

![](../images/lru-cache/1784891394865-361852596.png)

- **Composition:** LRUCache composes its HashMap and its head/tail sentinel nodes, neither makes sense without the cache instance that owns them.
- **Association:** LRUCache is associated with zero or more CacheEvictionListener instances, added independently of the cache’s own lifecycle.
- **Aggregation:** each HashMap entry points to a Node that also lives in the doubly linked list, the same node is shared by both structures at once.
- **Realization:** PrintEvictionListener realizes CacheEvictionListener; LeastRecentlyUsedStrategy realizes EvictionStrategy.

---

## 8. UML Class Diagram

![](../images/lru-cache/1784891406337-772960649.png)

Notice that LRUCache exposes only get() and put() publicly, everything else (addToFront, remove, moveToFront, evictLeastRecentlyUsed) is private. This is the Facade pattern in action, covered next.

---

## 9. Design Patterns Used

Three patterns make this design clean and genuinely extensible, not just a working solution.

---

### 9.1 Facade Pattern

![](../images/lru-cache/1784891396276-374708793.png)

**Why needed:** correctly maintaining a HashMap and a doubly linked list in sync is genuinely fiddly, exposing that complexity to callers invites bugs. **Why best:** LRUCache presents exactly two public methods, get and put, callers never need to know a linked list is involved at all. **What it solves:** keeps the tricky pointer manipulation entirely internal and testable in one place.

---

### 9.2 Strategy Pattern

![](../images/lru-cache/1784891397838-83368312.png)

**Why needed:** "least recently used" is one specific eviction rule among several real caches actually use (LFU, FIFO, random). **Why best:** framing eviction as a swappable EvictionStrategy means a future LFU cache reuses the exact same LRUCache scaffolding. **What it solves:** decouples "which entry to evict" from the cache’s core get/put mechanics.

---

### 9.3 Observer Pattern

![](../images/lru-cache/1784891399232-574859482.png)

**Why needed:** production systems often want to react to evictions, recording metrics, logging, or triggering a write-back to slower storage, without the cache itself knowing any of that. **Why best:** new listener types can be added freely without ever touching LRUCache’s own code. **What it solves:** keeps eviction notification fully decoupled from eviction mechanics.

---

## 10. Class Design

- **LRUCache:** responsibility is exposing get/put in O(1) while enforcing capacity. Attributes: capacity, map, head, tail, listeners. Methods: get(), put(), addEvictionListener(), size(), and private addToFront()/remove()/moveToFront()/evictLeastRecentlyUsed().
- **Node:** responsibility is holding one key-value pair plus its position in the usage order. Attributes: key, value, prev, next. No methods, purely a data holder.
- **PrintEvictionListener:** responsibility is a simple concrete reaction to an eviction (printing it). Methods: onEvict(key, value).

---

## 11. Interface Design

![](../images/lru-cache/1784891400637-738304524.png)

**EvictionStrategy** isolates the eviction rule itself, letting LRU be swapped for LFU or another policy. **CacheEvictionListener** isolates reactions to an eviction, letting metrics, logging, or write-back logic be added without ever touching the cache’s core.

---

## 12. Sequence Diagrams

Three workflows matter most: a successful get, a put that has room to spare, and a put that must evict first.

---

### 12.1 Cache Hit on get()

![](../images/lru-cache/1784891408120-196544802.png)

A hit does two things: it returns the value, and it moves that node to the front of the list, since it was just used.

---

### 12.2 put() Without Eviction

![](../images/lru-cache/1784891409836-323842602.png)

When the cache is below capacity, a new key is simply added to both the HashMap and the front of the linked list, no eviction needed.

---

### 12.3 put() With Eviction

![](../images/lru-cache/1784891411457-695825317.png)

When the cache is at capacity, the node at tail.prev, the true least recently used entry, is removed first, notifying any eviction listeners, before the new entry is added.

---

## 13. Important Workflows

![](../images/lru-cache/1784891402027-828829405.png)

- **Happy path, get hit:** HashMap lookup succeeds, node is moved to the front, value is returned.
- **Happy path, put update:** key already exists, its value is updated in place and the node is moved to the front.
- **Happy path, put insert with eviction:** key is new, cache is full, the tail.prev node is evicted, then the new node is added at the front.
- **Miss scenario:** get() on a key that was never inserted, or was already evicted, simply returns null/None/nullopt, no exception.

---

## 14. Public APIs / Methods

- **get(K key):** returns the value for key, or null/None/nullopt if absent, and marks the key as most recently used.
- **put(K key, V value):** inserts or updates a key, evicting the least recently used entry first if the cache is full.
- **addEvictionListener(CacheEvictionListener):** registers a listener to be notified on every future eviction.
- **size():** returns the current number of entries in the cache.

---

## 15. Exception Handling

![](../images/lru-cache/1784891403413-611439462.png)

- **Invalid input:** constructing an LRUCache with a zero or negative capacity throws immediately, an unusable cache should never be allowed to exist.
- **Resource unavailable:** not applicable in the in-memory version, but a distributed variant backed by a remote store would need to handle store timeouts here.
- **Business-rule violation:** attempting to bypass the capacity check (inserting without checking size first) is impossible by construction, put() always checks before inserting.
- **System failure:** a broken eviction listener throwing an exception should be caught and logged per-listener, not allowed to abort the eviction itself.

---

## 16. Concurrency Considerations

![](../images/lru-cache/1784891404800-732057685.png)

get() and put() both mutate the linked list (moveToFront, addToFront, remove), if two threads run these concurrently without protection, pointers can be corrupted, producing a broken list or a lost node entirely. **Both methods must be synchronized around the same lock** (a synchronized block in Java, a threading.Lock in Python, a std::mutex in C++) so no two pointer mutations can ever interleave.

---

## 17. Extensibility Discussion

- Swapping LRU for LFU (least frequently used) would mean introducing an EvictionStrategy implementation that tracks access counts instead of recency, without changing LRUCache’s get/put contract.
- Adding TTL (time-to-live) expiry would mean checking a stored expiry timestamp inside get(), evicting expired entries lazily on access.
- Adding a write-back listener that persists evicted entries to disk or a database is a pure CacheEvictionListener implementation, no core changes needed.
- Future work: sharding the cache across multiple instances for higher throughput would sit as a routing layer above LRUCache, not a change to it.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Node only holds data, LRUCache only manages capacity and ordering, listeners only react to evictions.
- **Open/Closed:** new eviction strategies and listener types can be added without modifying LRUCache’s public interface.
- **Liskov Substitution:** any CacheEvictionListener implementation can be registered without LRUCache needing to know which one it is.
- **Interface Segregation:** CacheEvictionListener and EvictionStrategy are each a single narrow method, no unnecessary methods to implement.
- **Dependency Inversion:** LRUCache depends on the CacheEvictionListener interface, never on a specific concrete listener.

---

## 19. Edge Cases

- Capacity of 1: every put() on a new key immediately evicts the single existing entry.
- Calling get() on an empty cache: must return null/None/nullopt cleanly, not throw.
- Calling put() repeatedly on the exact same key: value updates in place, size never grows past 1 entry for that key.
- Evicting while a listener is registered that itself calls back into the cache: must not cause reentrant corruption of the linked list.

---

## 20. Complexity Analysis

- **get():** O(1), a HashMap lookup plus a constant number of pointer updates.
- **put():** O(1) amortized, a HashMap lookup/insert plus a constant number of pointer updates, even when eviction is triggered.
- **Space:** O(capacity), exactly one HashMap entry and one linked list node per cached key, regardless of how many get/put calls have been made.

---

## 21. Database Design

![](../images/lru-cache/1784891413123-990795507.png)

The live cache itself is purely in-memory, but a production deployment still benefits from a lightweight audit trail. CACHE_INSTANCE stores configuration per named cache, CACHE_ENTRY optionally mirrors last-accessed metadata for monitoring, and EVICTION_LOG records every eviction for later analysis of hit/miss and eviction patterns.

---

## 22. Improvements & Follow-Up Questions

- How would you extend this to a distributed LRU cache shared across multiple servers?
- How would you add TTL-based expiry on top of the existing recency-based eviction?
- How would you make the cache safely support high-concurrency workloads without a single global lock becoming a bottleneck?
- How would you test that eviction always picks the true least recently used entry, especially under concurrent access?

---

## Complete Code Implementation

**Node:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Node<Integer, String> a = new Node<>(1, "A");
        Node<Integer, String> b = new Node<>(2, "B");
        a.next = b;
        b.prev = a;
        System.out.println("a: " + a.key + " -> " + a.value);
        System.out.println("a.next: " + a.next.key + " -> " + a.next.value);
        System.out.println("b.prev: " + b.prev.key + " -> " + b.prev.value);
        System.out.println("a.prev is null: " + (a.prev == null));
    }
}

class Node<K, V> {
    K key;
    V value;
    Node<K, V> prev;
    Node<K, V> next;

    Node(K key, V value) {
        this.key = key;
        this.value = value;
    }
}
```

**python**

```python
class Node:
    def __init__(self, key, value):
        self.key = key
        self.value = value
        self.prev = None
        self.next = None


def main():
    a = Node(1, "A")
    b = Node(2, "B")
    a.next = b
    b.prev = a
    print(f"a: {a.key} -> {a.value}")
    print(f"a.next: {a.next.key} -> {a.next.value}")
    print(f"b.prev: {b.prev.key} -> {b.prev.value}")
    print(f"a.prev is null: {'true' if a.prev is None else 'false'}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Node {
    int key;
    string value;
    Node* prev;
    Node* next;
    Node(int k, string v) : key(k), value(v), prev(nullptr), next(nullptr) {}
};

int main() {
    Node a(1, "A");
    Node b(2, "B");
    a.next = &b;
    b.prev = &a;
    cout << "a: " << a.key << " -> " << a.value << endl;
    cout << "a.next: " << a.next->key << " -> " << a.next->value << endl;
    cout << "b.prev: " << b.prev->key << " -> " << b.prev->value << endl;
    cout << "a.prev is null: " << (a.prev == nullptr ? "true" : "false") << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Node<K, V>
{
    public K key;
    public V value;
    public Node<K, V> prev;
    public Node<K, V> next;

    public Node(K key, V value)
    {
        this.key = key;
        this.value = value;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        Node<int, string> a = new Node<int, string>(1, "A");
        Node<int, string> b = new Node<int, string>(2, "B");
        a.next = b;
        b.prev = a;
        Console.WriteLine("a: " + a.key + " -> " + a.value);
        Console.WriteLine("a.next: " + a.next.key + " -> " + a.next.value);
        Console.WriteLine("b.prev: " + b.prev.key + " -> " + b.prev.value);
        Console.WriteLine("a.prev is null: " + (a.prev == null ? "true" : "false"));
    }
}
```

**go**

```go
package main

import "fmt"

type Node struct {
	key   interface{}
	value interface{}
	prev  *Node
	next  *Node
}

func NewNode(key, value interface{}) *Node {
	return &Node{key: key, value: value}
}

func main() {
	a := NewNode(1, "A")
	b := NewNode(2, "B")
	a.next = b
	b.prev = a
	fmt.Printf("a: %v -> %v\n", a.key, a.value)
	fmt.Printf("a.next: %v -> %v\n", a.next.key, a.next.value)
	fmt.Printf("b.prev: %v -> %v\n", b.prev.key, b.prev.value)
	fmt.Printf("a.prev is null: %v\n", a.prev == nil)
}
```

**CacheEvictionListener and PrintEvictionListener:**

**java**

```java
public class Main {
    public static void main(String[] args) {
        CacheEvictionListener<Integer, String> listener = new PrintEvictionListener<>();
        listener.onEvict(1, "A");
        listener.onEvict(2, "B");
    }
}

// Observer pattern: anything that wants to know when an entry is evicted
interface CacheEvictionListener<K, V> {
    void onEvict(K key, V value);
}

class PrintEvictionListener<K, V> implements CacheEvictionListener<K, V> {
    @Override
    public void onEvict(K key, V value) {
        System.out.println("Evicted: " + key + " -> " + value);
    }
}
```

**python**

```python
# Observer pattern: anything that wants to know when an entry is evicted
class CacheEvictionListener:
    def on_evict(self, key, value):
        raise NotImplementedError


class PrintEvictionListener(CacheEvictionListener):
    def on_evict(self, key, value):
        print(f"Evicted: {key} -> {value}")


def main():
    listener = PrintEvictionListener()
    listener.on_evict(1, "A")
    listener.on_evict(2, "B")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class CacheEvictionListener {
public:
    virtual void onEvict(int key, string value) = 0;
    virtual ~CacheEvictionListener() {}
};

class PrintEvictionListener : public CacheEvictionListener {
public:
    void onEvict(int key, string value) override {
        cout << "Evicted: " << key << " -> " << value << endl;
    }
};

int main() {
    PrintEvictionListener printer;
    CacheEvictionListener& listener = printer;
    listener.onEvict(1, "A");
    listener.onEvict(2, "B");
    return 0;
}
```

**csharp**

```csharp
using System;

interface CacheEvictionListener<K, V>
{
    void OnEvict(K key, V value);
}

class PrintEvictionListener<K, V> : CacheEvictionListener<K, V>
{
    public void OnEvict(K key, V value)
    {
        Console.WriteLine("Evicted: " + key + " -> " + value);
    }
}

public class Program
{
    static void Main(string[] args)
    {
        CacheEvictionListener<int, string> listener = new PrintEvictionListener<int, string>();
        listener.OnEvict(1, "A");
        listener.OnEvict(2, "B");
    }
}
```

**go**

```go
package main

import "fmt"

type CacheEvictionListener interface {
	OnEvict(key, value interface{})
}

type PrintEvictionListener struct{}

func (p *PrintEvictionListener) OnEvict(key, value interface{}) {
	fmt.Printf("Evicted: %v -> %v\n", key, value)
}

func main() {
	var listener CacheEvictionListener = &PrintEvictionListener{}
	listener.OnEvict(1, "A")
	listener.OnEvict(2, "B")
}
```

**LRUCache:**

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        LRUCache<Integer, String> cache = new LRUCache<>(2);
        cache.addEvictionListener(new PrintEvictionListener<>());

        cache.put(1, "A");
        cache.put(2, "B");
        System.out.println("get(1): " + cache.get(1));
        cache.put(3, "C");
        System.out.println("get(2): " + cache.get(2));
        System.out.println("get(3): " + cache.get(3));
        System.out.println("size: " + cache.size());
    }
}

// Facade pattern: only get() and put() are public, everything else is
// hidden pointer surgery on the internal HashMap plus doubly linked list
class LRUCache<K, V> {
    private final int capacity;
    private final Map<K, Node<K, V>> map;
    private final Node<K, V> head; // dummy head, head.next = most recently used
    private final Node<K, V> tail; // dummy tail, tail.prev = least recently used
    private final List<CacheEvictionListener<K, V>> listeners = new ArrayList<>();

    public LRUCache(int capacity) {
        if (capacity <= 0) {
            throw new IllegalArgumentException("capacity must be positive");
        }
        this.capacity = capacity;
        this.map = new HashMap<>();
        this.head = new Node<>(null, null);
        this.tail = new Node<>(null, null);
        head.next = tail;
        tail.prev = head;
    }

    public void addEvictionListener(CacheEvictionListener<K, V> listener) {
        listeners.add(listener);
    }

    public V get(K key) {
        Node<K, V> node = map.get(key);
        if (node == null) return null;
        moveToFront(node);
        return node.value;
    }

    public void put(K key, V value) {
        if (map.containsKey(key)) {
            Node<K, V> node = map.get(key);
            node.value = value;
            moveToFront(node);
            return;
        }
        if (map.size() == capacity) {
            evictLeastRecentlyUsed();
        }
        Node<K, V> node = new Node<>(key, value);
        map.put(key, node);
        addToFront(node);
    }

    private void addToFront(Node<K, V> node) {
        node.next = head.next;
        node.prev = head;
        head.next.prev = node;
        head.next = node;
    }

    private void remove(Node<K, V> node) {
        node.prev.next = node.next;
        node.next.prev = node.prev;
    }

    private void moveToFront(Node<K, V> node) {
        remove(node);
        addToFront(node);
    }

    private void evictLeastRecentlyUsed() {
        Node<K, V> lru = tail.prev;
        remove(lru);
        map.remove(lru.key);
        for (CacheEvictionListener<K, V> listener : listeners) {
            listener.onEvict(lru.key, lru.value);
        }
    }

    public int size() {
        return map.size();
    }
}

class Node<K, V> {
    K key;
    V value;
    Node<K, V> prev;
    Node<K, V> next;

    Node(K key, V value) {
        this.key = key;
        this.value = value;
    }
}

interface CacheEvictionListener<K, V> {
    void onEvict(K key, V value);
}

class PrintEvictionListener<K, V> implements CacheEvictionListener<K, V> {
    @Override
    public void onEvict(K key, V value) {
        System.out.println("Evicted: " + key + " -> " + value);
    }
}
```

**python**

```python
class Node:
    def __init__(self, key, value):
        self.key = key
        self.value = value
        self.prev = None
        self.next = None


class CacheEvictionListener:
    def on_evict(self, key, value):
        raise NotImplementedError


class PrintEvictionListener(CacheEvictionListener):
    def on_evict(self, key, value):
        print(f"Evicted: {key} -> {value}")


# Facade pattern: only get() and put() are public, everything else is
# hidden pointer surgery on the internal dict plus doubly linked list
class LRUCache:
    def __init__(self, capacity):
        if capacity <= 0:
            raise ValueError("capacity must be positive")
        self.capacity = capacity
        self.map = {}
        self.head = Node(None, None)  # dummy head, head.next = most recently used
        self.tail = Node(None, None)  # dummy tail, tail.prev = least recently used
        self.head.next = self.tail
        self.tail.prev = self.head
        self.listeners = []

    def add_eviction_listener(self, listener):
        self.listeners.append(listener)

    def get(self, key):
        node = self.map.get(key)
        if node is None:
            return None
        self._move_to_front(node)
        return node.value

    def put(self, key, value):
        if key in self.map:
            node = self.map[key]
            node.value = value
            self._move_to_front(node)
            return
        if len(self.map) == self.capacity:
            self._evict_least_recently_used()
        node = Node(key, value)
        self.map[key] = node
        self._add_to_front(node)

    def _add_to_front(self, node):
        node.next = self.head.next
        node.prev = self.head
        self.head.next.prev = node
        self.head.next = node

    def _remove(self, node):
        node.prev.next = node.next
        node.next.prev = node.prev

    def _move_to_front(self, node):
        self._remove(node)
        self._add_to_front(node)

    def _evict_least_recently_used(self):
        lru = self.tail.prev
        self._remove(lru)
        del self.map[lru.key]
        for listener in self.listeners:
            listener.on_evict(lru.key, lru.value)

    def size(self):
        return len(self.map)


def main():
    cache = LRUCache(2)
    cache.add_eviction_listener(PrintEvictionListener())

    cache.put(1, "A")
    cache.put(2, "B")
    print("get(1):", show(cache.get(1)))
    cache.put(3, "C")
    print("get(2):", show(cache.get(2)))
    print("get(3):", show(cache.get(3)))
    print("size:", cache.size())


def show(value):
    return "null" if value is None else value


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <unordered_map>
#include <vector>
#include <string>
#include <optional>
#include <stdexcept>
using namespace std;

struct Node {
    int key;
    string value;
    Node* prev;
    Node* next;
    Node(int k, string v) : key(k), value(v), prev(nullptr), next(nullptr) {}
};

class CacheEvictionListener {
public:
    virtual void onEvict(int key, string value) = 0;
    virtual ~CacheEvictionListener() {}
};

class PrintEvictionListener : public CacheEvictionListener {
public:
    void onEvict(int key, string value) override {
        cout << "Evicted: " << key << " -> " << value << endl;
    }
};

// Facade pattern: only get() and put() are public, everything else is
// hidden pointer surgery on the internal unordered_map plus doubly linked list
class LRUCache {
private:
    int capacity;
    unordered_map<int, Node*> cacheMap;
    Node* head; // dummy head, head->next = most recently used
    Node* tail; // dummy tail, tail->prev = least recently used
    vector<CacheEvictionListener*> listeners;

    void addToFront(Node* node) {
        node->next = head->next;
        node->prev = head;
        head->next->prev = node;
        head->next = node;
    }

    void remove(Node* node) {
        node->prev->next = node->next;
        node->next->prev = node->prev;
    }

    void moveToFront(Node* node) {
        remove(node);
        addToFront(node);
    }

    void evictLeastRecentlyUsed() {
        Node* lru = tail->prev;
        remove(lru);
        cacheMap.erase(lru->key);
        for (auto listener : listeners) {
            listener->onEvict(lru->key, lru->value);
        }
        delete lru;
    }

public:
    LRUCache(int capacity) : capacity(capacity) {
        if (capacity <= 0) {
            throw invalid_argument("capacity must be positive");
        }
        head = new Node(0, "");
        tail = new Node(0, "");
        head->next = tail;
        tail->prev = head;
    }

    void addEvictionListener(CacheEvictionListener* listener) {
        listeners.push_back(listener);
    }

    optional<string> get(int key) {
        if (cacheMap.find(key) == cacheMap.end()) {
            return nullopt;
        }
        Node* node = cacheMap[key];
        moveToFront(node);
        return node->value;
    }

    void put(int key, string value) {
        if (cacheMap.find(key) != cacheMap.end()) {
            Node* node = cacheMap[key];
            node->value = value;
            moveToFront(node);
            return;
        }
        if ((int)cacheMap.size() == capacity) {
            evictLeastRecentlyUsed();
        }
        Node* node = new Node(key, value);
        cacheMap[key] = node;
        addToFront(node);
    }

    int size() {
        return cacheMap.size();
    }
};

int main() {
    LRUCache cache(2);
    PrintEvictionListener listener;
    cache.addEvictionListener(&listener);

    cache.put(1, "A");
    cache.put(2, "B");
    auto result1 = cache.get(1);
    cout << "get(1): " << (result1.has_value() ? *result1 : "null") << endl;
    cache.put(3, "C");
    auto result2 = cache.get(2);
    cout << "get(2): " << (result2.has_value() ? *result2 : "null") << endl;
    auto result3 = cache.get(3);
    cout << "get(3): " << (result3.has_value() ? *result3 : "null") << endl;
    cout << "size: " << cache.size() << endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Node<K, V>
{
    public K key;
    public V value;
    public Node<K, V> prev;
    public Node<K, V> next;

    public Node(K key, V value)
    {
        this.key = key;
        this.value = value;
    }
}

interface CacheEvictionListener<K, V>
{
    void OnEvict(K key, V value);
}

class PrintEvictionListener<K, V> : CacheEvictionListener<K, V>
{
    public void OnEvict(K key, V value)
    {
        Console.WriteLine("Evicted: " + key + " -> " + value);
    }
}

class LRUCache<K, V>
{
    private readonly int capacity;
    private readonly Dictionary<K, Node<K, V>> map;
    private readonly Node<K, V> head;
    private readonly Node<K, V> tail;
    private readonly List<CacheEvictionListener<K, V>> listeners = new List<CacheEvictionListener<K, V>>();

    public LRUCache(int capacity)
    {
        if (capacity <= 0)
        {
            throw new ArgumentException("capacity must be positive");
        }
        this.capacity = capacity;
        this.map = new Dictionary<K, Node<K, V>>();
        this.head = new Node<K, V>(default(K), default(V));
        this.tail = new Node<K, V>(default(K), default(V));
        head.next = tail;
        tail.prev = head;
    }

    public void AddEvictionListener(CacheEvictionListener<K, V> listener)
    {
        listeners.Add(listener);
    }

    public V Get(K key)
    {
        Node<K, V> node;
        if (!map.TryGetValue(key, out node)) return default(V);
        MoveToFront(node);
        return node.value;
    }

    public void Put(K key, V value)
    {
        Node<K, V> existing;
        if (map.TryGetValue(key, out existing))
        {
            existing.value = value;
            MoveToFront(existing);
            return;
        }
        if (map.Count == capacity)
        {
            EvictLeastRecentlyUsed();
        }
        Node<K, V> node = new Node<K, V>(key, value);
        map[key] = node;
        AddToFront(node);
    }

    private void AddToFront(Node<K, V> node)
    {
        node.next = head.next;
        node.prev = head;
        head.next.prev = node;
        head.next = node;
    }

    private void Remove(Node<K, V> node)
    {
        node.prev.next = node.next;
        node.next.prev = node.prev;
    }

    private void MoveToFront(Node<K, V> node)
    {
        Remove(node);
        AddToFront(node);
    }

    private void EvictLeastRecentlyUsed()
    {
        Node<K, V> lru = tail.prev;
        Remove(lru);
        map.Remove(lru.key);
        foreach (CacheEvictionListener<K, V> listener in listeners)
        {
            listener.OnEvict(lru.key, lru.value);
        }
    }

    public int Size()
    {
        return map.Count;
    }
}

public class Program
{
    static string Show(string value)
    {
        return value == null ? "null" : value;
    }

    static void Main(string[] args)
    {
        LRUCache<int, string> cache = new LRUCache<int, string>(2);
        cache.AddEvictionListener(new PrintEvictionListener<int, string>());

        cache.Put(1, "A");
        cache.Put(2, "B");
        Console.WriteLine("get(1): " + Show(cache.Get(1)));
        cache.Put(3, "C");
        Console.WriteLine("get(2): " + Show(cache.Get(2)));
        Console.WriteLine("get(3): " + Show(cache.Get(3)));
        Console.WriteLine("size: " + cache.Size());
    }
}
```

**go**

```go
package main

import "fmt"

type Node struct {
	key   interface{}
	value interface{}
	prev  *Node
	next  *Node
}

func NewNode(key, value interface{}) *Node {
	return &Node{key: key, value: value}
}

type CacheEvictionListener interface {
	OnEvict(key, value interface{})
}

type PrintEvictionListener struct{}

func (p *PrintEvictionListener) OnEvict(key, value interface{}) {
	fmt.Printf("Evicted: %v -> %v\n", key, value)
}

type LRUCache struct {
	capacity  int
	cacheMap  map[interface{}]*Node
	head      *Node
	tail      *Node
	listeners []CacheEvictionListener
}

func NewLRUCache(capacity int) *LRUCache {
	if capacity <= 0 {
		panic("capacity must be positive")
	}
	head := NewNode(nil, nil)
	tail := NewNode(nil, nil)
	head.next = tail
	tail.prev = head
	return &LRUCache{
		capacity: capacity,
		cacheMap: make(map[interface{}]*Node),
		head:     head,
		tail:     tail,
	}
}

func (c *LRUCache) AddEvictionListener(listener CacheEvictionListener) {
	c.listeners = append(c.listeners, listener)
}

func (c *LRUCache) Get(key interface{}) interface{} {
	node, ok := c.cacheMap[key]
	if !ok {
		return nil
	}
	c.moveToFront(node)
	return node.value
}

func (c *LRUCache) Put(key, value interface{}) {
	if node, ok := c.cacheMap[key]; ok {
		node.value = value
		c.moveToFront(node)
		return
	}
	if len(c.cacheMap) == c.capacity {
		c.evictLeastRecentlyUsed()
	}
	node := NewNode(key, value)
	c.cacheMap[key] = node
	c.addToFront(node)
}

func (c *LRUCache) addToFront(node *Node) {
	node.next = c.head.next
	node.prev = c.head
	c.head.next.prev = node
	c.head.next = node
}

func (c *LRUCache) remove(node *Node) {
	node.prev.next = node.next
	node.next.prev = node.prev
}

func (c *LRUCache) moveToFront(node *Node) {
	c.remove(node)
	c.addToFront(node)
}

func (c *LRUCache) evictLeastRecentlyUsed() {
	lru := c.tail.prev
	c.remove(lru)
	delete(c.cacheMap, lru.key)
	for _, listener := range c.listeners {
		listener.OnEvict(lru.key, lru.value)
	}
}

func (c *LRUCache) Size() int {
	return len(c.cacheMap)
}

func orNull(value interface{}) interface{} {
	if value == nil {
		return "null"
	}
	return value
}

func main() {
	cache := NewLRUCache(2)
	cache.AddEvictionListener(&PrintEvictionListener{})

	cache.Put(1, "A")
	cache.Put(2, "B")
	fmt.Println("get(1):", orNull(cache.Get(1)))
	cache.Put(3, "C")
	fmt.Println("get(2):", orNull(cache.Get(2)))
	fmt.Println("get(3):", orNull(cache.Get(3)))
	fmt.Println("size:", cache.Size())
}
```

**Complete, self-contained, directly runnable file** (every class above combined into one file per language, exactly as you would actually copy, compile and run it):

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        LRUCache<Integer, String> cache = new LRUCache<>(2);
        cache.addEvictionListener(new PrintEvictionListener<>());

        cache.put(1, "A");
        cache.put(2, "B");
        System.out.println("get(1): " + cache.get(1));
        cache.put(3, "C");
        System.out.println("get(2): " + cache.get(2));
        System.out.println("get(3): " + cache.get(3));
    }
}

class Node<K, V> {
    K key;
    V value;
    Node<K, V> prev;
    Node<K, V> next;

    Node(K key, V value) {
        this.key = key;
        this.value = value;
    }
}

interface CacheEvictionListener<K, V> {
    void onEvict(K key, V value);
}

class PrintEvictionListener<K, V> implements CacheEvictionListener<K, V> {
    @Override
    public void onEvict(K key, V value) {
        System.out.println("Evicted: " + key + " -> " + value);
    }
}

class LRUCache<K, V> {
    private final int capacity;
    private final Map<K, Node<K, V>> map;
    private final Node<K, V> head;
    private final Node<K, V> tail;
    private final List<CacheEvictionListener<K, V>> listeners = new ArrayList<>();

    LRUCache(int capacity) {
        if (capacity <= 0) {
            throw new IllegalArgumentException("capacity must be positive");
        }
        this.capacity = capacity;
        this.map = new HashMap<>();
        this.head = new Node<>(null, null);
        this.tail = new Node<>(null, null);
        head.next = tail;
        tail.prev = head;
    }

    void addEvictionListener(CacheEvictionListener<K, V> listener) {
        listeners.add(listener);
    }

    V get(K key) {
        Node<K, V> node = map.get(key);
        if (node == null) return null;
        moveToFront(node);
        return node.value;
    }

    void put(K key, V value) {
        if (map.containsKey(key)) {
            Node<K, V> node = map.get(key);
            node.value = value;
            moveToFront(node);
            return;
        }
        if (map.size() == capacity) {
            evictLeastRecentlyUsed();
        }
        Node<K, V> node = new Node<>(key, value);
        map.put(key, node);
        addToFront(node);
    }

    private void addToFront(Node<K, V> node) {
        node.next = head.next;
        node.prev = head;
        head.next.prev = node;
        head.next = node;
    }

    private void remove(Node<K, V> node) {
        node.prev.next = node.next;
        node.next.prev = node.prev;
    }

    private void moveToFront(Node<K, V> node) {
        remove(node);
        addToFront(node);
    }

    private void evictLeastRecentlyUsed() {
        Node<K, V> lru = tail.prev;
        remove(lru);
        map.remove(lru.key);
        for (CacheEvictionListener<K, V> listener : listeners) {
            listener.onEvict(lru.key, lru.value);
        }
    }
}
```

**python**

```python
class Node:
    def __init__(self, key, value):
        self.key = key
        self.value = value
        self.prev = None
        self.next = None


class CacheEvictionListener:
    def on_evict(self, key, value):
        raise NotImplementedError


class PrintEvictionListener(CacheEvictionListener):
    def on_evict(self, key, value):
        print(f"Evicted: {key} -> {value}")


class LRUCache:
    def __init__(self, capacity):
        if capacity <= 0:
            raise ValueError("capacity must be positive")
        self.capacity = capacity
        self.map = {}
        self.head = Node(None, None)
        self.tail = Node(None, None)
        self.head.next = self.tail
        self.tail.prev = self.head
        self.listeners = []

    def add_eviction_listener(self, listener):
        self.listeners.append(listener)

    def get(self, key):
        node = self.map.get(key)
        if node is None:
            return None
        self._move_to_front(node)
        return node.value

    def put(self, key, value):
        if key in self.map:
            node = self.map[key]
            node.value = value
            self._move_to_front(node)
            return
        if len(self.map) == self.capacity:
            self._evict_least_recently_used()
        node = Node(key, value)
        self.map[key] = node
        self._add_to_front(node)

    def _add_to_front(self, node):
        node.next = self.head.next
        node.prev = self.head
        self.head.next.prev = node
        self.head.next = node

    def _remove(self, node):
        node.prev.next = node.next
        node.next.prev = node.prev

    def _move_to_front(self, node):
        self._remove(node)
        self._add_to_front(node)

    def _evict_least_recently_used(self):
        lru = self.tail.prev
        self._remove(lru)
        del self.map[lru.key]
        for listener in self.listeners:
            listener.on_evict(lru.key, lru.value)


def show(value):
    return "null" if value is None else value


if __name__ == "__main__":
    cache = LRUCache(2)
    cache.add_eviction_listener(PrintEvictionListener())

    cache.put(1, "A")
    cache.put(2, "B")
    print("get(1):", show(cache.get(1)))
    cache.put(3, "C")
    print("get(2):", show(cache.get(2)))
    print("get(3):", show(cache.get(3)))
```

**cpp**

```cpp
#include <iostream>
#include <unordered_map>
#include <vector>
#include <string>
#include <optional>
#include <stdexcept>
using namespace std;

struct Node {
    int key;
    string value;
    Node* prev;
    Node* next;
    Node(int k, string v) : key(k), value(v), prev(nullptr), next(nullptr) {}
};

class CacheEvictionListener {
public:
    virtual void onEvict(int key, string value) = 0;
    virtual ~CacheEvictionListener() {}
};

class PrintEvictionListener : public CacheEvictionListener {
public:
    void onEvict(int key, string value) override {
        cout << "Evicted: " << key << " -> " << value << endl;
    }
};

class LRUCache {
private:
    int capacity;
    unordered_map<int, Node*> cacheMap;
    Node* head;
    Node* tail;
    vector<CacheEvictionListener*> listeners;

    void addToFront(Node* node) {
        node->next = head->next;
        node->prev = head;
        head->next->prev = node;
        head->next = node;
    }

    void remove(Node* node) {
        node->prev->next = node->next;
        node->next->prev = node->prev;
    }

    void moveToFront(Node* node) {
        remove(node);
        addToFront(node);
    }

    void evictLeastRecentlyUsed() {
        Node* lru = tail->prev;
        remove(lru);
        cacheMap.erase(lru->key);
        for (auto listener : listeners) {
            listener->onEvict(lru->key, lru->value);
        }
        delete lru;
    }

public:
    LRUCache(int capacity) : capacity(capacity) {
        if (capacity <= 0) {
            throw invalid_argument("capacity must be positive");
        }
        head = new Node(0, "");
        tail = new Node(0, "");
        head->next = tail;
        tail->prev = head;
    }

    void addEvictionListener(CacheEvictionListener* listener) {
        listeners.push_back(listener);
    }

    optional<string> get(int key) {
        if (cacheMap.find(key) == cacheMap.end()) {
            return nullopt;
        }
        Node* node = cacheMap[key];
        moveToFront(node);
        return node->value;
    }

    void put(int key, string value) {
        if (cacheMap.find(key) != cacheMap.end()) {
            Node* node = cacheMap[key];
            node->value = value;
            moveToFront(node);
            return;
        }
        if ((int)cacheMap.size() == capacity) {
            evictLeastRecentlyUsed();
        }
        Node* node = new Node(key, value);
        cacheMap[key] = node;
        addToFront(node);
    }
};

int main() {
    LRUCache cache(2);
    PrintEvictionListener listener;
    cache.addEvictionListener(&listener);

    cache.put(1, "A");
    cache.put(2, "B");
    auto result1 = cache.get(1);
    cout << "get(1): " << (result1.has_value() ? *result1 : "null") << endl;
    cache.put(3, "C");
    auto result2 = cache.get(2);
    cout << "get(2): " << (result2.has_value() ? *result2 : "null") << endl;
    auto result3 = cache.get(3);
    cout << "get(3): " << (result3.has_value() ? *result3 : "null") << endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Node<K, V>
{
    public K key;
    public V value;
    public Node<K, V> prev;
    public Node<K, V> next;

    public Node(K key, V value)
    {
        this.key = key;
        this.value = value;
    }
}

interface CacheEvictionListener<K, V>
{
    void OnEvict(K key, V value);
}

class PrintEvictionListener<K, V> : CacheEvictionListener<K, V>
{
    public void OnEvict(K key, V value)
    {
        Console.WriteLine("Evicted: " + key + " -> " + value);
    }
}

class LRUCache<K, V>
{
    private readonly int capacity;
    private readonly Dictionary<K, Node<K, V>> map;
    private readonly Node<K, V> head;
    private readonly Node<K, V> tail;
    private readonly List<CacheEvictionListener<K, V>> listeners = new List<CacheEvictionListener<K, V>>();

    public LRUCache(int capacity)
    {
        if (capacity <= 0)
        {
            throw new ArgumentException("capacity must be positive");
        }
        this.capacity = capacity;
        this.map = new Dictionary<K, Node<K, V>>();
        this.head = new Node<K, V>(default(K), default(V));
        this.tail = new Node<K, V>(default(K), default(V));
        head.next = tail;
        tail.prev = head;
    }

    public void AddEvictionListener(CacheEvictionListener<K, V> listener)
    {
        listeners.Add(listener);
    }

    public V Get(K key)
    {
        Node<K, V> node;
        if (!map.TryGetValue(key, out node)) return default(V);
        MoveToFront(node);
        return node.value;
    }

    public void Put(K key, V value)
    {
        Node<K, V> existing;
        if (map.TryGetValue(key, out existing))
        {
            existing.value = value;
            MoveToFront(existing);
            return;
        }
        if (map.Count == capacity)
        {
            EvictLeastRecentlyUsed();
        }
        Node<K, V> node = new Node<K, V>(key, value);
        map[key] = node;
        AddToFront(node);
    }

    private void AddToFront(Node<K, V> node)
    {
        node.next = head.next;
        node.prev = head;
        head.next.prev = node;
        head.next = node;
    }

    private void Remove(Node<K, V> node)
    {
        node.prev.next = node.next;
        node.next.prev = node.prev;
    }

    private void MoveToFront(Node<K, V> node)
    {
        Remove(node);
        AddToFront(node);
    }

    private void EvictLeastRecentlyUsed()
    {
        Node<K, V> lru = tail.prev;
        Remove(lru);
        map.Remove(lru.key);
        foreach (CacheEvictionListener<K, V> listener in listeners)
        {
            listener.OnEvict(lru.key, lru.value);
        }
    }
}

public class Program
{
    static string Show(string value)
    {
        return value == null ? "null" : value;
    }

    static void Main(string[] args)
    {
        LRUCache<int, string> cache = new LRUCache<int, string>(2);
        cache.AddEvictionListener(new PrintEvictionListener<int, string>());

        cache.Put(1, "A");
        cache.Put(2, "B");
        Console.WriteLine("get(1): " + Show(cache.Get(1)));
        cache.Put(3, "C");
        Console.WriteLine("get(2): " + Show(cache.Get(2)));
        Console.WriteLine("get(3): " + Show(cache.Get(3)));
    }
}
```

**go**

```go
package main

import "fmt"

type Node struct {
	key   interface{}
	value interface{}
	prev  *Node
	next  *Node
}

func NewNode(key, value interface{}) *Node {
	return &Node{key: key, value: value}
}

type CacheEvictionListener interface {
	OnEvict(key, value interface{})
}

type PrintEvictionListener struct{}

func (p *PrintEvictionListener) OnEvict(key, value interface{}) {
	fmt.Printf("Evicted: %v -> %v\n", key, value)
}

type LRUCache struct {
	capacity  int
	cacheMap  map[interface{}]*Node
	head      *Node
	tail      *Node
	listeners []CacheEvictionListener
}

func NewLRUCache(capacity int) *LRUCache {
	if capacity <= 0 {
		panic("capacity must be positive")
	}
	head := NewNode(nil, nil)
	tail := NewNode(nil, nil)
	head.next = tail
	tail.prev = head
	return &LRUCache{
		capacity: capacity,
		cacheMap: make(map[interface{}]*Node),
		head:     head,
		tail:     tail,
	}
}

func (c *LRUCache) AddEvictionListener(listener CacheEvictionListener) {
	c.listeners = append(c.listeners, listener)
}

func (c *LRUCache) Get(key interface{}) interface{} {
	node, ok := c.cacheMap[key]
	if !ok {
		return nil
	}
	c.moveToFront(node)
	return node.value
}

func (c *LRUCache) Put(key, value interface{}) {
	if node, ok := c.cacheMap[key]; ok {
		node.value = value
		c.moveToFront(node)
		return
	}
	if len(c.cacheMap) == c.capacity {
		c.evictLeastRecentlyUsed()
	}
	node := NewNode(key, value)
	c.cacheMap[key] = node
	c.addToFront(node)
}

func (c *LRUCache) addToFront(node *Node) {
	node.next = c.head.next
	node.prev = c.head
	c.head.next.prev = node
	c.head.next = node
}

func (c *LRUCache) remove(node *Node) {
	node.prev.next = node.next
	node.next.prev = node.prev
}

func (c *LRUCache) moveToFront(node *Node) {
	c.remove(node)
	c.addToFront(node)
}

func (c *LRUCache) evictLeastRecentlyUsed() {
	lru := c.tail.prev
	c.remove(lru)
	delete(c.cacheMap, lru.key)
	for _, listener := range c.listeners {
		listener.OnEvict(lru.key, lru.value)
	}
}
func orNull(value interface{}) interface{} {
	if value == nil {
		return "null"
	}
	return value
}

func main() {
	cache := NewLRUCache(2)
	cache.AddEvictionListener(&PrintEvictionListener{})

	cache.Put(1, "A")
	cache.Put(2, "B")
	fmt.Println("get(1):", orNull(cache.Get(1)))
	cache.Put(3, "C")
	fmt.Println("get(2):", orNull(cache.Get(2)))
	fmt.Println("get(3):", orNull(cache.Get(3)))
}
```

---

## Folder Structure

**java**

```java
src/
  main/
    java/
      lrucache/
        Node.java
        CacheEvictionListener.java
        PrintEvictionListener.java
        LRUCache.java
        Main.java
```

**python**

```python
lru_cache/
  node.py
  cache_eviction_listener.py
  lru_cache.py
  main.py
```

**cpp**

```cpp
lru_cache/
  Node.h
  CacheEvictionListener.h
  LRUCache.h
  main.cpp
```

**csharp**

```csharp
lru_cache/
  Node.cs
  CacheEvictionListener.cs
  LruCache.cs
  Program.cs
```

**go**

```go
lru_cache/
  node.go
  cache_eviction_listener.go
  lru_cache.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] tree = {
            "src/",
            "  main/",
            "    java/",
            "      lrucache/",
            "        Node.java",
            "        CacheEvictionListener.java",
            "        PrintEvictionListener.java",
            "        LRUCache.java",
            "        Main.java"
        };
        for (String line : tree) {
            System.out.println(line);
        }
    }
}
```

---

## Interview Discussion Points

- Why use dummy head and tail sentinel nodes instead of tracking the real head/tail pointers directly? Sentinels remove every null check from addToFront/remove, every real node always has a genuine prev and next to update, which is what makes the pointer surgery O(1) and bug-free.
- Why does put() on an existing key still call moveToFront() even though the key was not "read"? Because the specification defines both get and put as a "use" of the key, updating a value is itself an access.
- What is the actual difference between this and a plain HashMap with a separate list of keys sorted by recency? Sorting a list on every access would be O(n log n) or worse, the doubly linked list gets the same recency ordering in O(1) per operation.

---

## Trade-offs & Alternative Designs

- A simpler alternative uses Java’s LinkedHashMap with access-order mode, which gives LRU behavior in a few lines, at the cost of hiding the actual mechanics this problem is meant to test understanding of.
- Using a single array with periodic compaction instead of a linked list would avoid pointer overhead, but moving an accessed element to the front would cost O(n), breaking the O(1) requirement.
- A more advanced production cache might use a "clock" or "second-chance" approximation instead of exact LRU ordering, trading a small amount of eviction accuracy for reduced per-access overhead at very large scale.

---

## Production Considerations & Best Practices

- Guard every linked list mutation with a single lock (or a concurrent-safe structure) to prevent the exact race condition described in section 16.
- Expose cache hit/miss counters alongside the eviction listener hook, so cache effectiveness can be monitored in production, not just its correctness.
- Consider capacity in terms of memory footprint, not just entry count, if values vary wildly in size, a fixed entry-count capacity can still let memory usage spike unexpectedly.
- Log evictions sparingly in high-throughput systems, a listener that prints on every eviction can itself become a performance bottleneck.
