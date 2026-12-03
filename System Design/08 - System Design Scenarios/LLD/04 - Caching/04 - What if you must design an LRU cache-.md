# What if you must design an LRU cache?

*LLD › Caching*

Difficulty: **Medium** · Read: 10 min · Tags: lru, cache, datastructures

> Designing an LRU cache with a hash map and a doubly linked list for constant time get and put.

Source: https://algorithmxlr8.io/system-design-scenario/lld-lru-cache-design

#### **Interviewer:**

What if you must design an LRU cache with a fixed capacity?

#### **Himanshu:**

An LRU cache, meaning least recently used, holds a limited number of items. When it is full and a new item comes in, it evicts the item that has not been used for the longest time. The challenge is to make both reading and writing fast, ideally constant time, while always knowing which item is the least recently used.

It must support two operations efficiently:

- get a value by key, and mark that key as recently used
- put a key and value, evicting the least recently used item if full

#### **Interviewer:**

Can you explain the idea with a simple real world example?

#### **Himanshu:**

Sure.

Think of a small stack of books on your desk with room for only five. Every time you use a book, you put it back on top. When you need space for a new one, you remove the book at the bottom, because it is the one you have not touched in the longest time.

The top of the stack is the most recently used and the bottom is the least recently used, which is exactly what we evict.

#### **Interviewer:**

What data structures would you use?

#### **Himanshu:**

The classic and most efficient design combines two structures that cover each other weakness.

- a hash map from key to node, which gives constant time lookup
- a doubly linked list that keeps items in order of recent use
- the most recently used item sits at the front, the least recently used at the back
- the map points directly to each list node so we can move or remove it instantly

#### **Interviewer:**

How do get and put work with these two structures?

#### **Himanshu:**

On a get, I look up the node in the map in constant time, move that node to the front of the list to mark it as recently used, and return its value. On a put, if the key exists I update it and move it to the front. If it is new and the cache is full, I remove the node at the back, the least recently used, delete it from the map, and insert the new node at the front. Because the list lets me move and remove nodes in constant time and the map gives instant access, both operations stay constant time.

#### **Interviewer:**

Why not use a simpler structure?

#### **Himanshu:**

A plain list or array would make finding or reordering an item slow, because you would have to scan to locate it. A map alone gives fast lookup but does not track usage order, so you could not tell which item to evict without scanning everything. Pairing the map with the doubly linked list is what makes both the lookup and the ordering fast at the same time.

#### **Interviewer:**

What about thread safety and the eviction rule?

#### **Himanshu:**

- guard get and put so concurrent threads do not corrupt the list and map
- keep the locked section short, just the pointer updates
- support a maximum size and evict from the back when it is exceeded
- optionally add expiry so items can also be dropped after a time limit

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

An LRU cache keeps a fixed number of items and evicts the least recently used when full, with fast reads and writes.

My approach is to:

- use a hash map for constant time lookup by key
- use a doubly linked list to track order, most recent at the front
- on every access move the item to the front, and evict from the back when full
- guard the operations for thread safety and optionally add expiry

The key idea is that the map gives speed and the linked list gives order, so together they deliver constant time LRU.
