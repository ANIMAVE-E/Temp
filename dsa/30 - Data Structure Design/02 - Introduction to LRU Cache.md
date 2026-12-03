# Introduction to LRU Cache

*Data Structure Design › LRU Cache*

> Learn how combining a hash map with a doubly linked list achieves O(1) get and put for a Least Recently Used cache

Source: https://algorithmxlr8.io/dsa-topic/data-structure-design-lru-cache

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/data-structure-design-lru-cache-e1611228b5a91acc1bd7.mp4)

[![Video lesson](images/data-structure-design-lru-cache/video-poster.webp)](https://media.algorithmxlr8.io/dsa/data-structure-design-lru-cache-e1611228b5a91acc1bd7.mp4)

## Introduction

An **LRU cache** (Least Recently Used cache) is a store of key value pairs with a fixed **capacity**. When it is full and a new key arrives, it throws away the entry that has gone the longest without being read or written.

Think of a small desk that holds only a few books. Every time you read a book, you put it on top of the pile. When the desk is full and you bring a new book, the book at the bottom goes back to the shelf. That is the book you touched longest ago.

LRU cache is one of the most asked design questions in interviews (LeetCode 146). It is hard because both operations must run in **O(1)** time, and no single textbook structure can do that alone. You have to combine two of them.

The cache has exactly two operations.

- **get(key)**: return the value for `key`, or `-1` if the key is not in the cache. A found key becomes the most recently used one.
- **put(key, value)**: add the key, or change its value if it is already there. The key becomes the most recently used one. If a new key does not fit, the least recently used key is removed first. Removing it is called **eviction**.

By the end of this doc you will be able to build an LRU cache where `get` and `put` both run in O(1). You will also know why every part of the design is needed.

![A hash map whose keys 1 and 2 point to nodes of a doubly linked list between head and tail, most recent node first](images/data-structure-design-lru-cache/01-overview-9ead51ac.png)

*The map finds a node in O(1). The list keeps nodes in order of use, most recent first.*

## 1. The Problem It Solves

We want a cache where `get` and `put` both take O(1) time, no matter how many keys are stored. To do that, the cache must answer two questions fast.

- **Where is this key?** We need it for every `get` and `put`.
- **Which key was used longest ago?** We need it for every eviction.

### The Naive Way Using an Array

Keep the keys in an array from least recently used at index 0 to most recently used at the end. Say the array holds keys 1, 2, 3 and 4.

Now call `get(2)`. We scan from index 0 and find key 2 at index 1. To make it the most recent, we shift key 3 and key 4 one cell left and write key 2 at index 3.

![Array of keys 1 to 4 where key 2 is found at index 1 and keys 3 and 4 shift left](images/data-structure-design-lru-cache/02-naive-array-e1a4b8b0.png)

*On an array, get(2) scans to find the key and then shifts every later cell left.*

The scan costs O(n) and the shift costs O(n), where n is the number of keys. An eviction removes index 0 and shifts the whole array, which is O(n) again.

### Other first ideas

A **hash map** alone finds a key in O(1), but it has no order. To find the least recently used key, you would have to store a time with each key and scan all of them. That is O(n).

An **ordered map** (a balanced binary search tree such as `std::map` or `TreeMap`) keyed by last use time keeps the order for us. It gives the right answer, but each operation costs O(log n) and not O(1).

| Approach | get | put | Why it falls short |
|---|---|---|---|
| Array in order of use | O(n) | O(n) | Scan and shift on every call |
| Hash map only | O(1) | O(n) | No order, so eviction scans all keys |
| Ordered map by time | O(log n) | O(log n) | Correct but not O(1) |
| Hash map + doubly linked list | **O(1)** | **O(1)** | Fast lookup and fast reorder |

So one structure gives fast lookup and another gives fast reordering. The next section joins them.

## 2. The Core Idea

Use two structures together. Each one does one job.

- A **doubly linked list** holds one node per key, in order of use. The most recently used node sits at the front and the least recently used node sits at the back. A **node** stores `key` and `value`. It also keeps two links, `prev` to the node before it and `next` to the node after it.
- A **hash map** maps each key to **its node** in the list, not to its value. So `map[key]` hands us the exact node in O(1).

![get(key) uses a map lookup to reach its node, then unlinks and relinks that node at the front](images/data-structure-design-lru-cache/03-core-idea-bba7fdf0.png)

*The map jumps straight to the node. Moving the node to the front is a few link changes.*

> 💡 **Map key → node, list in order of use.** The map finds the node in O(1), and the list moves or removes it in O(1).

Why does this work? Every time a key is used, its node moves to the front. So the list is always sorted by last use, and the least recently used key is always the last node. Eviction never searches. It just takes the last node.

Why must the map store nodes and not values? A `get` must also move the key to the front. If the map held only the value, we would know the answer but not where the key sits in the list. We would be back to an O(n) scan.

## 3. Why a Doubly Linked List

Every `get` on an existing key removes its node from the middle of the list and puts it at the front. Removing a node means linking its previous neighbour straight to its next neighbour.

In a **singly linked list** a node only knows `next`. To find the node before it, you must walk from the front. That walk is O(n).

In a **doubly linked list** every node also knows `prev`. The map gives us the node and the node gives us both neighbours. Then two pointer changes finish the job.

![The list head, key 1, key 2, key 3, tail. node.prev points at key 1, node is key 2 and node.next is key 3.](images/data-structure-design-lru-cache/04-unlink-2c152048.png)

*To remove key 2, link key 1 and key 3 to each other. Both are reachable from the node itself.*

Here is the unlink in code. The small program builds the list 1, 2, 3 and then unlinks key 2. Here `node` is the node for key 2, `prevNode` is key 1 and `nextNode` is key 3.

**cpp**

```cpp
#include <iostream>
using namespace std;

struct Node {
    int key;
    Node* prev;
    Node* next;
    Node(int k) : key(k), prev(nullptr), next(nullptr) {}
};

int main() {
    Node* head = new Node(-1);
    Node* one = new Node(1);
    Node* two = new Node(2);
    Node* three = new Node(3);
    Node* tail = new Node(-1);
    head->next = one; one->prev = head;
    one->next = two; two->prev = one;
    two->next = three; three->prev = two;
    three->next = tail; tail->prev = three;

    Node* node = two;
    Node* prevNode = node->prev;
    Node* nextNode = node->next;
    prevNode->next = nextNode;
    nextNode->prev = prevNode;

    cout << "key 1 next: " << one->next->key << endl;
    cout << "key 3 prev: " << three->prev->key << endl;
    cout << "List:";
    for (Node* cur = head->next; cur != tail; cur = cur->next) {
        cout << " " << cur->key;
    }
    cout << endl;

    Node* cur = head;
    while (cur != nullptr) {
        Node* next = cur->next;
        delete cur;
        cur = next;
    }
    delete two;
    return 0;
}
```

**java**

```java
public class Main {
    static class Node {
        int key;
        Node prev;
        Node next;

        Node(int key) {
            this.key = key;
        }
    }

    public static void main(String[] args) {
        Node head = new Node(-1);
        Node one = new Node(1);
        Node two = new Node(2);
        Node three = new Node(3);
        Node tail = new Node(-1);
        head.next = one; one.prev = head;
        one.next = two; two.prev = one;
        two.next = three; three.prev = two;
        three.next = tail; tail.prev = three;

        Node node = two;
        Node prevNode = node.prev;
        Node nextNode = node.next;
        prevNode.next = nextNode;
        nextNode.prev = prevNode;

        System.out.println("key 1 next: " + one.next.key);
        System.out.println("key 3 prev: " + three.prev.key);
        StringBuilder sb = new StringBuilder("List:");
        for (Node cur = head.next; cur != tail; cur = cur.next) {
            sb.append(" ").append(cur.key);
        }
        System.out.println(sb);
    }
}
```

**python**

```python
class Node:
    def __init__(self, key):
        self.key = key
        self.prev = None
        self.next = None


def main():
    head = Node(-1)
    one = Node(1)
    two = Node(2)
    three = Node(3)
    tail = Node(-1)
    head.next = one
    one.prev = head
    one.next = two
    two.prev = one
    two.next = three
    three.prev = two
    three.next = tail
    tail.prev = three

    node = two
    prev_node = node.prev
    next_node = node.next
    prev_node.next = next_node
    next_node.prev = prev_node

    print("key 1 next:", one.next.key)
    print("key 3 prev:", three.prev.key)
    keys = []
    cur = head.next
    while cur is not tail:
        keys.append(str(cur.key))
        cur = cur.next
    print("List: " + " ".join(keys))


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Text;

public class Program
{
    private class Node
    {
        public int Key;
        public Node Prev;
        public Node Next;

        public Node(int key)
        {
            Key = key;
        }
    }

    static void Main()
    {
        Node head = new Node(-1);
        Node one = new Node(1);
        Node two = new Node(2);
        Node three = new Node(3);
        Node tail = new Node(-1);
        head.Next = one; one.Prev = head;
        one.Next = two; two.Prev = one;
        two.Next = three; three.Prev = two;
        three.Next = tail; tail.Prev = three;

        Node node = two;
        Node prevNode = node.Prev;
        Node nextNode = node.Next;
        prevNode.Next = nextNode;
        nextNode.Prev = prevNode;

        Console.WriteLine("key 1 next: " + one.Next.Key);
        Console.WriteLine("key 3 prev: " + three.Prev.Key);
        StringBuilder sb = new StringBuilder("List:");
        for (Node cur = head.Next; cur != tail; cur = cur.Next)
        {
            sb.Append(" ").Append(cur.Key);
        }
        Console.WriteLine(sb.ToString());
    }
}
```

**go**

```go
package main

import "fmt"

type Node struct {
	key        int
	prev, next *Node
}

func main() {
	head := &Node{key: -1}
	one := &Node{key: 1}
	two := &Node{key: 2}
	three := &Node{key: 3}
	tail := &Node{key: -1}
	head.next, one.prev = one, head
	one.next, two.prev = two, one
	two.next, three.prev = three, two
	three.next, tail.prev = tail, three

	node := two
	prevNode := node.prev
	nextNode := node.next
	prevNode.next = nextNode
	nextNode.prev = prevNode

	fmt.Println("key 1 next:", one.next.key)
	fmt.Println("key 3 prev:", three.prev.key)
	fmt.Print("List:")
	for cur := head.next; cur != tail; cur = cur.next {
		fmt.Print(" ", cur.key)
	}
	fmt.Println()
}
```

After these four lines, key 1 points forward to key 3 and key 3 points back to key 1. Key 2 is out of the list and no loop ran. The program prints exactly this and then the list 1 3.

> **Note:** A singly linked list can still insert at a known place in O(1). What it cannot do in O(1) is remove a node from the middle. LRU does that on every repeated access.

## 4. Sentinel Head and Tail Nodes

A **sentinel** (or dummy node) is an extra node that never holds real data. We keep two of them: `head` before the first real node and `tail` after the last real node.

- `head.next` is always the most recently used node.
- `tail.prev` is always the least recently used node.
- In an empty cache, `head.next` is `tail` and `tail.prev` is `head`.

![Empty cache with head linked to tail, and a cache with one entry key 1 between head and tail](images/data-structure-design-lru-cache/05-sentinels-2f0d1873.png)

*Sentinels are always there, so every real node has a real neighbour on both sides.*

Why bother? Without sentinels, the first node has no `prev` and the last node has no `next`. Removing the only node would need its own null check. So would adding to an empty list.

With sentinels every real node has a neighbour on both sides, so two small helpers cover every case.

- `removeNode(node)`: link `node.prev` and `node.next` to each other, as in the last section.
- `insertAtFront(node)`: first set `node.next = head.next` and `node.prev = head`. Then point the old first node back to `node` with `head.next.prev = node`. Last of all, set `head.next = node`.

> **Note:** In `insertAtFront`, change `head.next` last. If you change it first, you lose the link to the old first node.

## 5. How Get and Put Work

With the map, the list and the two helpers, each operation is a short recipe.

### get(key)

- Look up `key` in the map. If it is not there, return `-1`.
- Otherwise take its node. Call `removeNode(node)` and then `insertAtFront(node)`.
- Return `node.value`.

### put(key, value)

- If `key` is already in the map, update `node.value` and move the node to the front. Then stop. There is no eviction, because no new key was added.
- If the key is new and the map size equals the capacity, the cache is full. Take `lru = tail.prev`. Remove it from the list and erase `lru.key` from the map.
- Create a new node and insert it at the front. Then store it in the map.

![Decision chart for put. A key already in the map is updated and moved to the front. Otherwise a full cache evicts tail.prev and then a new node is added at the front.](images/data-structure-design-lru-cache/06-put-flow-d5f34684.png)

*put checks for an existing key first, then for a full cache.*

> 💡 **Every use moves the node to the front, and eviction always takes `tail.prev`.** Both get and put count as a use.

The node keeps its own `key` for one reason. When we evict `tail.prev`, we need that key to erase the entry from the map.

## 6. Step by Step Example

Take a cache with capacity 2 and run these calls in order: `put(1, 1)`, `put(2, 2)`, `get(1)`, `put(3, 3)`, `get(2)`. We write the list from front (most recent) to back (least recent).

### Insert Key 1

The cache is empty, so key 1 is new and there is room. A node for key 1 goes right after `head`. The list is now 1. The map holds key 1 and the size is 1 of 2.

![Head, node key 1 value 1, tail, with map key 1 pointing at the node](images/data-structure-design-lru-cache/07-put-1-f8ac6b4a.png)

*After put(1, 1) the cache holds one node.*

### Insert Key 2

Key 2 is new. The size is 1, which is less than 2, so there is room. The node for key 2 goes to the front. The list is now 2, 1 and the map holds keys 1 and 2. The size is 2 of 2, so the cache is full.

![Head, key 2, key 1, tail, with map keys 2 and 1 pointing at their nodes](images/data-structure-design-lru-cache/08-put-2-0cd5a261.png)

*The newest key, 2, sits at the front. Key 1 is now the least recent.*

### Read Key 1

Key 1 is in the map, so `get` returns **1**. Its node is removed and inserted at the front. The list is now 1, 2. The map does not change.

![Head, key 1, key 2, tail after get(1)](images/data-structure-design-lru-cache/09-get-1-d67ba87f.png)

*Reading key 1 makes it the most recent, so key 2 is now at the back.*

### Insert Key 3 and Evict Key 2

Key 3 is new. The size is 2, which equals the capacity, so we must evict. `tail.prev` is the node for key 2. We unlink it and erase key 2 from the map.

![Head, key 1, then key 2 marked for eviction as tail.prev, then tail](images/data-structure-design-lru-cache/10-evict-579c0f75.png)

*The node right before tail is the least recently used one, key 2.*

Then the node for key 3 goes to the front. The list is now 3, 1 and the map holds keys 1 and 3.

![Head, key 3, key 1, tail, with map keys 3 and 1](images/data-structure-design-lru-cache/11-put-3-6e0187ad.png)

*After put(3, 3) the cache holds keys 3 and 1. Key 2 is gone.*

### Read Key 2

Key 2 is not in the map any more, so `get` returns **-1**. Nothing changes and the list stays 3, 1.

| Step | Call | Returns | List from front to back | Map keys | What changed |
|---|---|---|---|---|---|
| 1 | put(1, 1) | none | 1 | 1 | new node at front |
| 2 | put(2, 2) | none | 2, 1 | 1, 2 | new node at front and cache full |
| 3 | get(1) | 1 | 1, 2 | 1, 2 | key 1 moved to front |
| 4 | put(3, 3) | none | 3, 1 | 1, 3 | key 2 evicted and key 3 added |
| 5 | get(2) | -1 | 3, 1 | 1, 3 | nothing since key 2 is gone |

Look at step 4. Key 1 was added first, so a "first in, first out" cache would have removed key 1. LRU removed **key 2** because `get(1)` in step 3 made key 1 recent. LRU follows the order of use, not the order of insertion.

## 7. Code Implementation

`LRUCache` is built with a capacity. `get(key)` returns the value or `-1` and marks the key as recent. `put(key, value)` adds or updates a key and evicts the least recently used key when a new key does not fit.

Python uses snake_case helper names (`_remove_node`, `_insert_at_front`). C# uses PascalCase for methods and node fields. Go calls the map `items` because `map` is a keyword in Go. It builds the cache with `NewLRUCache`.

**cpp**

```cpp
#include <iostream>
#include <unordered_map>
using namespace std;

class LRUCache {
    struct Node {
        int key, value;
        Node* prev;
        Node* next;
        Node(int k, int v) : key(k), value(v), prev(nullptr), next(nullptr) {}
    };

    int capacity;
    unordered_map<int, Node*> map;
    Node* head;
    Node* tail;

    void removeNode(Node* node) {
        node->prev->next = node->next;
        node->next->prev = node->prev;
    }

    void insertAtFront(Node* node) {
        node->next = head->next;
        node->prev = head;
        head->next->prev = node;
        head->next = node;
    }

public:
    LRUCache(int cap) : capacity(cap) {
        head = new Node(-1, -1);
        tail = new Node(-1, -1);
        head->next = tail;
        tail->prev = head;
    }

    int get(int key) {
        auto it = map.find(key);
        if (it == map.end()) {
            return -1;
        }
        Node* node = it->second;
        removeNode(node);
        insertAtFront(node);
        return node->value;
    }

    void put(int key, int value) {
        auto it = map.find(key);
        if (it != map.end()) {
            Node* node = it->second;
            node->value = value;
            removeNode(node);
            insertAtFront(node);
            return;
        }
        if ((int)map.size() == capacity) {
            Node* lru = tail->prev;
            removeNode(lru);
            map.erase(lru->key);
            delete lru;
        }
        Node* fresh = new Node(key, value);
        insertAtFront(fresh);
        map[key] = fresh;
    }

    ~LRUCache() {
        Node* cur = head;
        while (cur != nullptr) {
            Node* next = cur->next;
            delete cur;
            cur = next;
        }
    }
};

int main() {
    LRUCache cache(2);
    cache.put(1, 1);
    cache.put(2, 2);
    cout << cache.get(1) << endl;
    cache.put(3, 3);
    cout << cache.get(2) << endl;
    return 0;
}
```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        LRUCache cache = new LRUCache(2);
        cache.put(1, 1);
        cache.put(2, 2);
        System.out.println(cache.get(1));
        cache.put(3, 3);
        System.out.println(cache.get(2));
    }
}

class LRUCache {
    static class Node {
        int key, value;
        Node prev;
        Node next;

        Node(int key, int value) {
            this.key = key;
            this.value = value;
        }
    }

    private final int capacity;
    private final Map<Integer, Node> map = new HashMap<>();
    private final Node head = new Node(-1, -1);
    private final Node tail = new Node(-1, -1);

    public LRUCache(int capacity) {
        this.capacity = capacity;
        head.next = tail;
        tail.prev = head;
    }

    private void removeNode(Node node) {
        node.prev.next = node.next;
        node.next.prev = node.prev;
    }

    private void insertAtFront(Node node) {
        node.next = head.next;
        node.prev = head;
        head.next.prev = node;
        head.next = node;
    }

    public int get(int key) {
        Node node = map.get(key);
        if (node == null) {
            return -1;
        }
        removeNode(node);
        insertAtFront(node);
        return node.value;
    }

    public void put(int key, int value) {
        Node node = map.get(key);
        if (node != null) {
            node.value = value;
            removeNode(node);
            insertAtFront(node);
            return;
        }
        if (map.size() == capacity) {
            Node lru = tail.prev;
            removeNode(lru);
            map.remove(lru.key);
        }
        Node fresh = new Node(key, value);
        insertAtFront(fresh);
        map.put(key, fresh);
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


class LRUCache:
    def __init__(self, capacity):
        self.capacity = capacity
        self.map = {}
        self.head = Node(-1, -1)
        self.tail = Node(-1, -1)
        self.head.next = self.tail
        self.tail.prev = self.head

    def _remove_node(self, node):
        node.prev.next = node.next
        node.next.prev = node.prev

    def _insert_at_front(self, node):
        node.next = self.head.next
        node.prev = self.head
        self.head.next.prev = node
        self.head.next = node

    def get(self, key):
        if key not in self.map:
            return -1
        node = self.map[key]
        self._remove_node(node)
        self._insert_at_front(node)
        return node.value

    def put(self, key, value):
        if key in self.map:
            node = self.map[key]
            node.value = value
            self._remove_node(node)
            self._insert_at_front(node)
            return
        if len(self.map) == self.capacity:
            lru = self.tail.prev
            self._remove_node(lru)
            del self.map[lru.key]
        fresh = Node(key, value)
        self._insert_at_front(fresh)
        self.map[key] = fresh


if __name__ == "__main__":
    cache = LRUCache(2)
    cache.put(1, 1)
    cache.put(2, 2)
    print(cache.get(1))
    cache.put(3, 3)
    print(cache.get(2))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class LRUCache
{
    private class Node
    {
        public int Key;
        public int Value;
        public Node Prev;
        public Node Next;

        public Node(int key, int value)
        {
            Key = key;
            Value = value;
        }
    }

    private readonly int capacity;
    private readonly Dictionary<int, Node> map = new Dictionary<int, Node>();
    private readonly Node head = new Node(-1, -1);
    private readonly Node tail = new Node(-1, -1);

    public LRUCache(int capacity)
    {
        this.capacity = capacity;
        head.Next = tail;
        tail.Prev = head;
    }

    private void RemoveNode(Node node)
    {
        node.Prev.Next = node.Next;
        node.Next.Prev = node.Prev;
    }

    private void InsertAtFront(Node node)
    {
        node.Next = head.Next;
        node.Prev = head;
        head.Next.Prev = node;
        head.Next = node;
    }

    public int Get(int key)
    {
        if (!map.TryGetValue(key, out Node node))
        {
            return -1;
        }
        RemoveNode(node);
        InsertAtFront(node);
        return node.Value;
    }

    public void Put(int key, int value)
    {
        if (map.TryGetValue(key, out Node node))
        {
            node.Value = value;
            RemoveNode(node);
            InsertAtFront(node);
            return;
        }
        if (map.Count == capacity)
        {
            Node lru = tail.Prev;
            RemoveNode(lru);
            map.Remove(lru.Key);
        }
        Node fresh = new Node(key, value);
        InsertAtFront(fresh);
        map[key] = fresh;
    }
}

public class Program
{
    static void Main()
    {
        LRUCache cache = new LRUCache(2);
        cache.Put(1, 1);
        cache.Put(2, 2);
        Console.WriteLine(cache.Get(1));
        cache.Put(3, 3);
        Console.WriteLine(cache.Get(2));
    }
}
```

**go**

```go
package main

import "fmt"

type Node struct {
	key, value int
	prev, next *Node
}

type LRUCache struct {
	capacity int
	items    map[int]*Node
	head     *Node
	tail     *Node
}

func NewLRUCache(capacity int) *LRUCache {
	head := &Node{key: -1, value: -1}
	tail := &Node{key: -1, value: -1}
	head.next = tail
	tail.prev = head
	return &LRUCache{capacity: capacity, items: make(map[int]*Node), head: head, tail: tail}
}

func (c *LRUCache) removeNode(node *Node) {
	node.prev.next = node.next
	node.next.prev = node.prev
}

func (c *LRUCache) insertAtFront(node *Node) {
	node.next = c.head.next
	node.prev = c.head
	c.head.next.prev = node
	c.head.next = node
}

func (c *LRUCache) Get(key int) int {
	node, ok := c.items[key]
	if !ok {
		return -1
	}
	c.removeNode(node)
	c.insertAtFront(node)
	return node.value
}

func (c *LRUCache) Put(key, value int) {
	if node, ok := c.items[key]; ok {
		node.value = value
		c.removeNode(node)
		c.insertAtFront(node)
		return
	}
	if len(c.items) == c.capacity {
		lru := c.tail.prev
		c.removeNode(lru)
		delete(c.items, lru.key)
	}
	fresh := &Node{key: key, value: value}
	c.insertAtFront(fresh)
	c.items[key] = fresh
}

func main() {
	cache := NewLRUCache(2)
	cache.Put(1, 1)
	cache.Put(2, 2)
	fmt.Println(cache.Get(1))
	cache.Put(3, 3)
	fmt.Println(cache.Get(2))
}
```

- `head` and `tail` are sentinels linked to each other in the constructor, so the list starts empty with no null links.
- `removeNode` joins the node's two neighbours. `insertAtFront` puts a node right after `head`, and changes `head.next` last.
- `get` returns `-1` for a missing key. For a found key it moves the node to the front before returning its value.
- `put` checks for an existing key first. An update never evicts.
- When `map.size() == capacity` and the key is new, `tail.prev` is the least recently used node. It is unlinked and its key is erased from the map.
- The C++ version frees the evicted node with `delete` and frees every node in the destructor. Java, Python, C# and Go have garbage collection.

The `main` at the end of each program runs the calls from the dry run. It prints 1 for `get(1)` and -1 for `get(2)`. The code assumes capacity is at least 1, which LeetCode 146 guarantees.

> **Note:** Libraries have ready made versions: `LinkedHashMap` with access order in Java and `OrderedDict` with `move_to_end` in Python. In an interview you are usually asked to build the map and list yourself, as above.

## 8. Time and Space Complexity

Every step inside `get` and `put` is one map operation or a fixed number of pointer changes. Nothing loops over the list.

| Operation | Time | Space | Why |
|---|---|---|---|
| get(key) | O(1) | O(1) | Map lookup, removeNode, insertAtFront |
| put on an existing key | O(1) | O(1) | Map lookup, update, move to front |
| put on a new key with room | O(1) | O(1) extra | Create node, insert at front, map insert |
| put on a new key when full | O(1) | O(1) extra | Unlink tail.prev, map erase, then insert |
| Whole cache | O(1) per call | O(capacity) | One node and one map entry per key |

The O(1) for map operations is the average case of a hash map. A bad run of hash collisions can be slower, but with a good hash function the expected cost per call stays O(1).

Space is O(capacity). There are at most capacity nodes and capacity map entries, plus the two sentinel nodes.

## 9. Common Mistakes

These are the bugs that show up most often when people write an LRU cache.

- **Not moving the node on get.** A read is a use too. If `get` does not move the node to the front, the cache evicts in insertion order. Fix: call `removeNode` and `insertAtFront` in `get`.
- **Removing the node from the list but not from the map.** The map still points to an evicted node, so a later `get` returns a value that should be gone and may break the list. Fix: erase `lru.key` from the map on every eviction.
- **Evicting before checking for an existing key.** Updating a key does not add an entry, so it must never evict. Fix: handle the existing key case first and return.
- **Mixing up the capacity check.** Either evict before inserting when `size == capacity`, or insert first and evict when `size > capacity`. Using `>` before inserting lets the cache grow to capacity + 1. Fix: pick one rule and use it exactly.
- **Using a singly linked list.** Removing a node from the middle then needs a walk to find the node before it, which is O(n). Fix: store both `prev` and `next`.
- **Changing head.next too early in insertAtFront.** The link to the old first node is lost and the list breaks. Fix: set the new node's links first and update `head.next` last.

## 10. When To Use It

Look for these signals in a problem statement.

- It asks you to **design** a data structure with a fixed capacity.
- When full, it must remove the item **used longest ago**.
- It needs **lookup by key** and **reordering** at the same time, both in O(1).
- It talks about caching pages, results or sessions. It may also mention recently viewed items.

### Classic problems

- LRU Cache (LeetCode 146): this exact design
- LFU Cache (LeetCode 460): evict the least frequently used key and break ties by recency, using one list per frequency
- All O`one Data Structure (LeetCode 432): a doubly linked list of count buckets plus a hash map
- Insert Delete GetRandom O(1) (LeetCode 380): a hash map paired with an array instead of a list

## 11. Key Takeaways

- An LRU cache has a fixed capacity. When it is full, it evicts the key that was used longest ago.
- Both `get` and `put` must be O(1). That needs a hash map and a doubly linked list working together.
- The map stores key → node, so a key's node is found without walking the list.
- The list keeps nodes in order of use: `head.next` is the most recent and `tail.prev` is the least recent.
- The list must be doubly linked so a node can be removed from the middle in O(1).
- Sentinel head and tail nodes remove every null check from `removeNode` and `insertAtFront`.
- Every use moves the node to the front. An update never evicts. An eviction must also erase the key from the map.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [LRU Cache](https://leetcode.com/problems/lru-cache/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Data%20Structure%20Design/lru-cache.md) |
