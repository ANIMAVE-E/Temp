# Introduction to Indexed Heap

*Heaps › Indexed Heap*

> Learn how an indexed heap maintains a position map alongside the heap array to support O(log n) decreaseKey, the operation a plain heap cannot do efficiently

Source: https://algorithmxlr8.io/dsa-topic/heaps-indexed-heap

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/heaps-indexed-heap-9afe3b5c2aacf84414d9.mp4)

[![Video lesson](images/heaps-indexed-heap/video-poster.webp)](https://media.algorithmxlr8.io/dsa/heaps-indexed-heap-9afe3b5c2aacf84414d9.mp4)

## Introduction

An **indexed heap** is a normal binary heap with one extra array. That array remembers where every element sits inside the heap right now. It is also called an **indexed priority queue**.

Think of a hospital waiting room sorted by urgency. A plain list only tells the nurse who is most urgent. When a patient in the middle of the queue suddenly gets worse, the nurse must find that exact patient fast and move them up. The indexed heap is that list plus a seat map, so the nurse finds the patient at once.

That one extra array makes a new operation fast. It changes the priority of an element that is already inside the heap. In a min heap this is called **decreaseKey**. Dijkstra's shortest path and Prim's minimum spanning tree both need it, and interviewers like to ask why.

By the end you will be able to build an indexed heap yourself and explain when it beats the simple lazy deletion trick.

![Heap array A=2, C=4, B=9, D=15, E=7 at indices 0 to 4, and below it the position map A→0, B→2, C→1, D→3, E→4](images/heaps-indexed-heap/01-overview-90c9df1f.png)

*The heap array says who sits at each index. The position map says at which index each element sits.*

## 1. The Problem It Solves

A **binary min heap** is a complete binary tree stored in an array. Every parent's key is less than or equal to the keys of its children. The **key** is the priority value, and the smallest key always sits at the root, index 0.

In the array the node at index i has its parent at `(i − 1) / 2` (integer division). Its children are at `2i + 1` and `2i + 2`. Insert and extractMin both run in O(log n) because they walk only one path of the tree.

Here is the heap we will use through the whole doc. Five graph nodes A to E wait inside it, each keyed by its current shortest distance from the source, as in Dijkstra's algorithm.

| Index | Node | Key (distance) |
|---|---|---|
| 0 | A | 2 |
| 1 | C | 4 |
| 2 | B | 9 |
| 3 | D | 15 |
| 4 | E | 7 |

![The same heap drawn as a tree: A=2 at the root, C=4 and B=9 below it, D=15 and E=7 under C](images/heaps-indexed-heap/04-tree-f1dabcf5.png)

*The same array read as a tree. Every parent is smaller than or equal to its children.*

Let us check the heap rule. A=2 is above C=4 and B=9. C=4 is above D=15 and E=7. Every parent is smaller, so this is a valid min heap.

### The Naive Way

Now Dijkstra finds a shorter path to D of length 3. It wants to lower D's key from 15 to 3 so that D comes out of the heap earlier. But where is D in the array? The heap rule only says that parents are smaller than children. It says nothing about where a given node ended up.

So a plain heap has to do a **linear scan**: check index 0, 1, 2 and so on until it finds D.

![Linear scan over the heap array. A, C and B are checked and are not D. D is found at index 3 and E is not reached, so there are 4 checks in total](images/heaps-indexed-heap/02-linear-scan-04543c77.png)

*Finding D takes 4 checks here and up to n checks in general.*

### Why the Naive Way Is Slow

The scan costs O(n). Moving D up to its right place after that costs only O(log n). So the whole decreaseKey costs **O(n)**, and the scan is the slow part.

Dijkstra may call decreaseKey once per edge. With E edges and V nodes that is up to O(E × V) work just for searching. That is far worse than the O(E log V) the algorithm should take.

## 2. The Core Idea

Keep a second array called `position[]`. Here `position[x]` is the index where element x sits in the heap array right now. Every time an element moves, update its entry.

Now decreaseKey never searches. It reads `position[D]` in O(1), changes D's key and sifts D up. To **sift up** means to keep swapping the element with its parent while it is smaller than that parent.

![decreaseKey(D, 3) reads positionD and gets index 3 in O(1). Then it sifts up to fix the heap order in O(log n)](images/heaps-indexed-heap/03-core-idea-f21efe00.png)

*decreaseKey becomes an O(1) lookup plus an O(log n) sift.*

> 💡 **An indexed heap is a plain heap plus position[] that is updated on every swap.** The lookup becomes O(1), so decreaseKey drops from O(n) to O(log n).

Why does this work? Elements only ever move inside the heap through swaps. If every swap also writes the new index of both elements into `position[]`, the map can never go out of date. So the lookup is always right.

Why not just keep every element at a fixed index? The heap is fast only because it can move elements around to keep the smallest at the root. The position map lets the heap move freely and simply records where everything went.

## 3. How It Works

An indexed heap keeps three arrays. Each element has an **identity**, which is a number from 0 to n − 1 that names it. A graph node id is a good example. In our example A=0, B=1, C=2, D=3 and E=4.

- `heap[i]`: the identity stored at heap index i (index → identity).
- `position[id]`: the heap index where identity id sits now, or −1 if it is not in the heap (identity → index).
- `dist[id]`: the key of identity id. Comparisons in the heap use `dist[heap[i]]`.

The first two arrays are inverses of each other. For every id in the heap `heap[position[id]] = id`. For every index in use `position[heap[i]] = i`.

| Identity | Node | position[id] | dist[id] |
|---|---|---|---|
| 0 | A | 0 | 2 |
| 1 | B | 2 | 9 |
| 2 | C | 1 | 4 |
| 3 | D | 3 | 15 |
| 4 | E | 4 | 7 |

### The Swap Helper

Both directions must change together. When a sift swaps heap indices i and j, the two identities trade cells in `heap[]`. Then `position[]` must get the new index of both of them.

![Before the swap heap1=C and heap3=D. After it heap1=D and heap3=C, so positionD=1 and positionC=3](images/heaps-indexed-heap/05-swap-2594b2d1.png)

*A swap changes two cells of heap[] and two entries of position[].*

So every move goes through one small function called `swapNodes`. Sift up, sift down and extractMin never move elements in any other way.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

struct IndexedMinHeap {
    vector<int> heap;
    vector<int> position;

    void swapNodes(int i, int j) {
        swap(heap[i], heap[j]);
        position[heap[i]] = i;
        position[heap[j]] = j;
    }
};

int main() {
    string names = "ABCDE";
    IndexedMinHeap h;
    h.heap = {0, 2, 1, 3, 4};
    h.position = {0, 2, 1, 3, 4};
    h.swapNodes(1, 3);
    cout << "heap:";
    for (int id : h.heap) cout << " " << names[id];
    cout << endl;
    cout << "position[D] = " << h.position[3] << endl;
    cout << "position[C] = " << h.position[2] << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String names = "ABCDE";
        IndexedMinHeap h = new IndexedMinHeap();
        h.heap = new int[]{0, 2, 1, 3, 4};
        h.position = new int[]{0, 2, 1, 3, 4};
        h.swapNodes(1, 3);
        StringBuilder line = new StringBuilder("heap:");
        for (int id : h.heap) line.append(" ").append(names.charAt(id));
        System.out.println(line);
        System.out.println("position[D] = " + h.position[3]);
        System.out.println("position[C] = " + h.position[2]);
    }
}

class IndexedMinHeap {
    int[] heap;
    int[] position;

    void swapNodes(int i, int j) {
        int temp = heap[i];
        heap[i] = heap[j];
        heap[j] = temp;
        position[heap[i]] = i;
        position[heap[j]] = j;
    }
}

```

**python**

```python
class IndexedMinHeap:
    def __init__(self, heap, position):
        self.heap = heap
        self.position = position

    def swap_nodes(self, i, j):
        self.heap[i], self.heap[j] = self.heap[j], self.heap[i]
        self.position[self.heap[i]] = i
        self.position[self.heap[j]] = j


if __name__ == "__main__":
    names = "ABCDE"
    h = IndexedMinHeap([0, 2, 1, 3, 4], [0, 2, 1, 3, 4])
    h.swap_nodes(1, 3)
    print("heap:", " ".join(names[i] for i in h.heap))
    print("position[D] =", h.position[3])
    print("position[C] =", h.position[2])
```

**csharp**

```csharp
using System;

class IndexedMinHeap
{
    int[] heap = { 0, 2, 1, 3, 4 };
    int[] position = { 0, 2, 1, 3, 4 };

    void SwapNodes(int i, int j)
    {
        (heap[i], heap[j]) = (heap[j], heap[i]);
        position[heap[i]] = i;
        position[heap[j]] = j;
    }

    static void Main()
    {
        string names = "ABCDE";
        var h = new IndexedMinHeap();
        h.SwapNodes(1, 3);
        Console.Write("heap:");
        foreach (int id in h.heap) Console.Write(" " + names[id]);
        Console.WriteLine();
        Console.WriteLine("position[D] = " + h.position[3]);
        Console.WriteLine("position[C] = " + h.position[2]);
    }
}
```

**go**

```go
package main

import "fmt"

type IndexedMinHeap struct {
	heap     []int
	position []int
}

func (h *IndexedMinHeap) swapNodes(i, j int) {
	h.heap[i], h.heap[j] = h.heap[j], h.heap[i]
	h.position[h.heap[i]] = i
	h.position[h.heap[j]] = j
}

func main() {
	names := "ABCDE"
	h := &IndexedMinHeap{
		heap:     []int{0, 2, 1, 3, 4},
		position: []int{0, 2, 1, 3, 4},
	}
	h.swapNodes(1, 3)
	fmt.Print("heap:")
	for _, id := range h.heap {
		fmt.Print(" ", string(names[id]))
	}
	fmt.Println()
	fmt.Println("position[D] =", h.position[3])
	fmt.Println("position[C] =", h.position[2])
}
```

The swap of the two cells updates the index → identity direction. The two lines after it write the new indices into `position[]`, which updates the identity → index direction. The main program swaps indices 1 and 3 of our heap and prints `position[D] = 1` and `position[C] = 3`.

> **Note:** If any code moves an element without calling `swapNodes`, `position[]` goes stale. A later decreaseKey then sifts the wrong element. Route every move through the one helper.

### The Operations

- **insert(id, key)**: put id in the first free cell `heap[size]` and set `position[id] = size`. Grow size by 1 and then sift up from that cell.
- **decreaseKey(id, newKey)**: if id is in the heap and newKey is smaller, set `dist[id] = newKey` and sift up from `position[id]`.
- **extractMin()**: remember the root and swap it with the last cell. Shrink size by 1 and set the old root's position to −1. Then **sift down** from index 0, which means swapping with the smaller child while that child is smaller.
- **contains(id)**: check `position[id] ≠ −1` in O(1).

## 4. Step by Step Example

We run two operations on the heap from section 1. First comes `decreaseKey(D, 3)` and then `extractMin()`. Each step shows the heap array and what changes in `position[]`.

Where does the new distance come from? Dijkstra has just taken node S out of the heap with distance 1. S has an edge to D of weight 2. So the path through S reaches D with length 1 + 2 = 3, which is much shorter than 15.

### Look Up D and Lower Its Key

Read `position[D]` and it gives 3 in O(1). Set D's key to 3. D now sits at index 3 with key 3. Its parent is C=4 at index (3 − 1) / 2 = 1. Since 3 < 4 the heap rule is broken, so D must sift up.

![Heap tree with D lowered to 3 at index 3, its parent C=4 at index 1 highlighted](images/heaps-indexed-heap/06-dk-update-8c6cca38.png)

*position[D] gives index 3 at once. D=3 is now smaller than its parent C=4.*

### Sift D Up

3 < 4, so swap indices 1 and 3. D is now at index 1 and C is at index 3. So `position[D] = 1` and `position[C] = 3`. The new parent of index 1 is A=2 at index 0. Since 3 ≥ 2 the sift stops.

![Heap after decreaseKey with A=2 at the root. D=3 is at index 1 and B=9 at index 2. C=4 is at index 3 and E=7 at index 4](images/heaps-indexed-heap/07-dk-done-3b9676fb.png)

*One swap with C and the heap is valid again. D stops under A.*

### Take Out the Root A

Dijkstra now pops the smallest node. The root is A with key 2. Size goes from 5 to 4 and A swaps with the last cell at index 4. So E=7 lands at the root, and `position[A] = −1` marks A as gone.

![A=2 removed with positionA=-1. E=7 moved to the root with D=3 and B=9 below it and C=4 under D](images/heaps-indexed-heap/08-extract-move-7d36c376.png)

*The last element E moves to the root and A leaves the heap.*

### Sift E Down

E=7 at index 0 has children D=3 at index 1 and B=9 at index 2. The smaller child is D=3. Since 3 < 7 we swap indices 0 and 1. Now `position[D] = 0` and `position[E] = 1`.

![D=3 now at the root. E=7 is at index 1 with its child C=4 at index 3, and B=9 is at index 2](images/heaps-indexed-heap/09-extract-sift-030076e5.png)

*E swaps with its smaller child D=3.*

### Sift E Down Again

E=7 at index 1 has a left child C=4 at index 3. The right child index 4 is not below size 4, so it does not count. Since 4 < 7 we swap indices 1 and 3. Now `position[C] = 1` and `position[E] = 3`. Index 3 has no children, so the sift stops.

![Final heap D=3, C=4, B=9, E=7 at indices 0 to 3 with position D→0, C→1, B→2, E→3, A→-1](images/heaps-indexed-heap/10-extract-done-b28e050f.png)

*The heap is valid again and every position entry matches the array.*

| Step | Action | heap[] after | position[] changes |
|---|---|---|---|
| Start | none | A2, C4, B9, D15, E7 | A0, C1, B2, D3, E4 |
| 1 | position[D] = 3 and key 15 → 3 | A2, C4, B9, D3, E7 | none |
| 2 | 3 < 4 so swap 1 and 3. 3 ≥ 2 so stop | A2, D3, B9, C4, E7 | D1, C3 |
| 3 | swap 0 and 4, size 5 → 4 | E7, D3, B9, C4 | E0, A −1 |
| 4 | 3 < 7: swap 0 and 1 | D3, E7, B9, C4 | D0, E1 |
| 5 | 4 < 7: swap 1 and 3 | D3, C4, B9, E7 | C1, E3 |

extractMin returns **(A, 2)** and the heap ends as **D3, C4, B9, E7**. decreaseKey needed one O(1) lookup and one swap. extractMin needed two swaps. Both stay within the tree height of O(log n).

## 5. Code Implementation

`IndexedMinHeap(n)` holds identities 0 to n − 1. It supports `insert`, `decreaseKey`, `extractMin`, `contains` and `isEmpty`. Every move goes through `swapNodes`. Keys are 64 bit integers, so long path lengths do not overflow.

C# uses PascalCase names. Python uses snake_case names like `decrease_key` and `extract_min`, and it starts every key at infinity. In C++ the line `friend int main();` only lets main print the private arrays.

**cpp**

```cpp
#include <climits>
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

class IndexedMinHeap {
    vector<int> heap;
    vector<int> position;
    vector<long long> dist;
    int size;

    void swapNodes(int i, int j) {
        swap(heap[i], heap[j]);
        position[heap[i]] = i;
        position[heap[j]] = j;
    }

    void siftUp(int i) {
        while (i > 0) {
            int parent = (i - 1) / 2;
            if (dist[heap[i]] < dist[heap[parent]]) {
                swapNodes(i, parent);
                i = parent;
            } else {
                break;
            }
        }
    }

    void siftDown(int i) {
        while (true) {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < size && dist[heap[left]] < dist[heap[smallest]]) smallest = left;
            if (right < size && dist[heap[right]] < dist[heap[smallest]]) smallest = right;
            if (smallest == i) break;
            swapNodes(i, smallest);
            i = smallest;
        }
    }

public:
    explicit IndexedMinHeap(int n)
        : heap(n), position(n, -1), dist(n, LLONG_MAX), size(0) {}

    bool isEmpty() const { return size == 0; }

    bool contains(int identity) const { return position[identity] != -1; }

    void insert(int identity, long long priority) {
        dist[identity] = priority;
        heap[size] = identity;
        position[identity] = size;
        size++;
        siftUp(size - 1);
    }

    void decreaseKey(int identity, long long newPriority) {
        if (!contains(identity) || newPriority >= dist[identity]) return;
        dist[identity] = newPriority;
        siftUp(position[identity]);
    }

    friend int main();

    pair<int, long long> extractMin() {
        int minIdentity = heap[0];
        long long minDist = dist[minIdentity];
        size--;
        swapNodes(0, size);
        position[minIdentity] = -1;
        if (size > 0) siftDown(0);
        return {minIdentity, minDist};
    }
};

int main() {
    string names = "ABCDE";
    IndexedMinHeap h(5);
    h.insert(0, 2);
    h.insert(2, 4);
    h.insert(1, 9);
    h.insert(3, 15);
    h.insert(4, 7);
    h.decreaseKey(3, 3);
    auto [id, key] = h.extractMin();
    cout << "extractMin returns (" << names[id] << ", " << key << ")" << endl;
    cout << "heap:";
    for (int i = 0; i < h.size; i++) cout << " " << names[h.heap[i]] << h.dist[h.heap[i]];
    cout << endl;
    cout << "contains(A): " << (h.contains(0) ? "true" : "false") << endl;
    return 0;
}
```

**java**

```java
import java.util.Arrays;

public class Main {
    public static void main(String[] args) {
        String names = "ABCDE";
        IndexedMinHeap h = new IndexedMinHeap(5);
        h.insert(0, 2);
        h.insert(2, 4);
        h.insert(1, 9);
        h.insert(3, 15);
        h.insert(4, 7);
        h.decreaseKey(3, 3);
        IndexedMinHeap.Result res = h.extractMin();
        System.out.println("extractMin returns (" + names.charAt(res.identity) + ", " + res.dist + ")");
        StringBuilder line = new StringBuilder("heap:");
        for (int i = 0; i < h.size; i++) line.append(" ").append(names.charAt(h.heap[i])).append(h.dist[h.heap[i]]);
        System.out.println(line);
        System.out.println("contains(A): " + h.contains(0));
    }
}

class IndexedMinHeap {
    int[] heap;
    int[] position;
    long[] dist;
    int size;

    static class Result {
        int identity;
        long dist;

        Result(int identity, long dist) {
            this.identity = identity;
            this.dist = dist;
        }
    }

    IndexedMinHeap(int n) {
        heap = new int[n];
        position = new int[n];
        Arrays.fill(position, -1);
        dist = new long[n];
        Arrays.fill(dist, Long.MAX_VALUE);
        size = 0;
    }

    boolean isEmpty() {
        return size == 0;
    }

    boolean contains(int identity) {
        return position[identity] != -1;
    }

    void swapNodes(int i, int j) {
        int temp = heap[i];
        heap[i] = heap[j];
        heap[j] = temp;
        position[heap[i]] = i;
        position[heap[j]] = j;
    }

    void siftUp(int i) {
        while (i > 0) {
            int parent = (i - 1) / 2;
            if (dist[heap[i]] < dist[heap[parent]]) {
                swapNodes(i, parent);
                i = parent;
            } else {
                break;
            }
        }
    }

    void siftDown(int i) {
        while (true) {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < size && dist[heap[left]] < dist[heap[smallest]]) smallest = left;
            if (right < size && dist[heap[right]] < dist[heap[smallest]]) smallest = right;
            if (smallest == i) break;
            swapNodes(i, smallest);
            i = smallest;
        }
    }

    void insert(int identity, long priority) {
        dist[identity] = priority;
        heap[size] = identity;
        position[identity] = size;
        size++;
        siftUp(size - 1);
    }

    void decreaseKey(int identity, long newPriority) {
        if (!contains(identity) || newPriority >= dist[identity]) return;
        dist[identity] = newPriority;
        siftUp(position[identity]);
    }

    Result extractMin() {
        int minIdentity = heap[0];
        long minDist = dist[minIdentity];
        size--;
        swapNodes(0, size);
        position[minIdentity] = -1;
        if (size > 0) siftDown(0);
        return new Result(minIdentity, minDist);
    }
}

```

**python**

```python
class IndexedMinHeap:
    def __init__(self, n):
        self.heap = [0] * n
        self.position = [-1] * n
        self.dist = [float('inf')] * n
        self.size = 0

    def is_empty(self):
        return self.size == 0

    def contains(self, identity):
        return self.position[identity] != -1

    def swap_nodes(self, i, j):
        self.heap[i], self.heap[j] = self.heap[j], self.heap[i]
        self.position[self.heap[i]] = i
        self.position[self.heap[j]] = j

    def sift_up(self, i):
        while i > 0:
            parent = (i - 1) // 2
            if self.dist[self.heap[i]] < self.dist[self.heap[parent]]:
                self.swap_nodes(i, parent)
                i = parent
            else:
                break

    def sift_down(self, i):
        while True:
            left = 2 * i + 1
            right = 2 * i + 2
            smallest = i
            if left < self.size and self.dist[self.heap[left]] < self.dist[self.heap[smallest]]:
                smallest = left
            if right < self.size and self.dist[self.heap[right]] < self.dist[self.heap[smallest]]:
                smallest = right
            if smallest == i:
                break
            self.swap_nodes(i, smallest)
            i = smallest

    def insert(self, identity, priority):
        self.dist[identity] = priority
        self.heap[self.size] = identity
        self.position[identity] = self.size
        self.size += 1
        self.sift_up(self.size - 1)

    def decrease_key(self, identity, new_priority):
        if not self.contains(identity) or new_priority >= self.dist[identity]:
            return
        self.dist[identity] = new_priority
        self.sift_up(self.position[identity])

    def extract_min(self):
        min_identity = self.heap[0]
        min_dist = self.dist[min_identity]
        self.size -= 1
        self.swap_nodes(0, self.size)
        self.position[min_identity] = -1
        if self.size > 0:
            self.sift_down(0)
        return min_identity, min_dist


if __name__ == "__main__":
    names = "ABCDE"
    h = IndexedMinHeap(5)
    h.insert(0, 2)
    h.insert(2, 4)
    h.insert(1, 9)
    h.insert(3, 15)
    h.insert(4, 7)
    h.decrease_key(3, 3)
    identity, key = h.extract_min()
    print(f"extractMin returns ({names[identity]}, {key})")
    print("heap:", " ".join(names[h.heap[i]] + str(h.dist[h.heap[i]]) for i in range(h.size)))
    print("contains(A):", "true" if h.contains(0) else "false")
```

**csharp**

```csharp
using System;

class IndexedMinHeap
{
    int[] heap;
    int[] position;
    long[] dist;
    int size;

    public IndexedMinHeap(int n)
    {
        heap = new int[n];
        position = new int[n];
        Array.Fill(position, -1);
        dist = new long[n];
        Array.Fill(dist, long.MaxValue);
        size = 0;
    }

    public bool IsEmpty()
    {
        return size == 0;
    }

    public bool Contains(int identity)
    {
        return position[identity] != -1;
    }

    void SwapNodes(int i, int j)
    {
        (heap[i], heap[j]) = (heap[j], heap[i]);
        position[heap[i]] = i;
        position[heap[j]] = j;
    }

    void SiftUp(int i)
    {
        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (dist[heap[i]] < dist[heap[parent]])
            {
                SwapNodes(i, parent);
                i = parent;
            }
            else
            {
                break;
            }
        }
    }

    void SiftDown(int i)
    {
        while (true)
        {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < size && dist[heap[left]] < dist[heap[smallest]]) smallest = left;
            if (right < size && dist[heap[right]] < dist[heap[smallest]]) smallest = right;
            if (smallest == i) break;
            SwapNodes(i, smallest);
            i = smallest;
        }
    }

    public void Insert(int identity, long priority)
    {
        dist[identity] = priority;
        heap[size] = identity;
        position[identity] = size;
        size++;
        SiftUp(size - 1);
    }

    public void DecreaseKey(int identity, long newPriority)
    {
        if (!Contains(identity) || newPriority >= dist[identity]) return;
        dist[identity] = newPriority;
        SiftUp(position[identity]);
    }

    public (int identity, long dist) ExtractMin()
    {
        int minIdentity = heap[0];
        long minDist = dist[minIdentity];
        size--;
        SwapNodes(0, size);
        position[minIdentity] = -1;
        if (size > 0) SiftDown(0);
        return (minIdentity, minDist);
    }

    static void Main()
    {
        string names = "ABCDE";
        var h = new IndexedMinHeap(5);
        h.Insert(0, 2);
        h.Insert(2, 4);
        h.Insert(1, 9);
        h.Insert(3, 15);
        h.Insert(4, 7);
        h.DecreaseKey(3, 3);
        var (id, key) = h.ExtractMin();
        Console.WriteLine("extractMin returns (" + names[id] + ", " + key + ")");
        Console.Write("heap:");
        for (int i = 0; i < h.size; i++) Console.Write(" " + names[h.heap[i]] + h.dist[h.heap[i]]);
        Console.WriteLine();
        Console.WriteLine("contains(A): " + (h.Contains(0) ? "true" : "false"));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
)

type IndexedMinHeap struct {
	heap     []int
	position []int
	dist     []int64
	size     int
}

func newIndexedMinHeap(n int) *IndexedMinHeap {
	h := &IndexedMinHeap{
		heap:     make([]int, n),
		position: make([]int, n),
		dist:     make([]int64, n),
	}
	for i := 0; i < n; i++ {
		h.position[i] = -1
		h.dist[i] = math.MaxInt64
	}
	return h
}

func (h *IndexedMinHeap) isEmpty() bool {
	return h.size == 0
}

func (h *IndexedMinHeap) contains(identity int) bool {
	return h.position[identity] != -1
}

func (h *IndexedMinHeap) swapNodes(i, j int) {
	h.heap[i], h.heap[j] = h.heap[j], h.heap[i]
	h.position[h.heap[i]] = i
	h.position[h.heap[j]] = j
}

func (h *IndexedMinHeap) siftUp(i int) {
	for i > 0 {
		parent := (i - 1) / 2
		if h.dist[h.heap[i]] < h.dist[h.heap[parent]] {
			h.swapNodes(i, parent)
			i = parent
		} else {
			break
		}
	}
}

func (h *IndexedMinHeap) siftDown(i int) {
	for {
		left := 2*i + 1
		right := 2*i + 2
		smallest := i
		if left < h.size && h.dist[h.heap[left]] < h.dist[h.heap[smallest]] {
			smallest = left
		}
		if right < h.size && h.dist[h.heap[right]] < h.dist[h.heap[smallest]] {
			smallest = right
		}
		if smallest == i {
			break
		}
		h.swapNodes(i, smallest)
		i = smallest
	}
}

func (h *IndexedMinHeap) insert(identity int, priority int64) {
	h.dist[identity] = priority
	h.heap[h.size] = identity
	h.position[identity] = h.size
	h.size++
	h.siftUp(h.size - 1)
}

func (h *IndexedMinHeap) decreaseKey(identity int, newPriority int64) {
	if !h.contains(identity) || newPriority >= h.dist[identity] {
		return
	}
	h.dist[identity] = newPriority
	h.siftUp(h.position[identity])
}

func (h *IndexedMinHeap) extractMin() (int, int64) {
	minIdentity := h.heap[0]
	minDist := h.dist[minIdentity]
	h.size--
	h.swapNodes(0, h.size)
	h.position[minIdentity] = -1
	if h.size > 0 {
		h.siftDown(0)
	}
	return minIdentity, minDist
}

func main() {
	names := "ABCDE"
	h := newIndexedMinHeap(5)
	h.insert(0, 2)
	h.insert(2, 4)
	h.insert(1, 9)
	h.insert(3, 15)
	h.insert(4, 7)
	h.decreaseKey(3, 3)
	id, key := h.extractMin()
	fmt.Printf("extractMin returns (%c, %d)\n", names[id], key)
	fmt.Print("heap:")
	for i := 0; i < h.size; i++ {
		fmt.Printf(" %c%d", names[h.heap[i]], h.dist[h.heap[i]])
	}
	fmt.Println()
	fmt.Println("contains(A):", h.contains(0))
}
```

- The constructor fills `position` with −1, which means nobody is in the heap yet. It fills `dist` with the largest value.
- `siftUp` compares `dist[heap[i]]` with the parent at `(i − 1) / 2` and swaps while the child is smaller.
- `siftDown` picks the smaller of the children at `2i + 1` and `2i + 2`, counting only those below `size`. It stops when the parent is already the smallest.
- `insert` writes the identity into `heap[size]` and sets `position[identity] = size` before sifting up, so the map is right from the start.
- `decreaseKey` returns early if the identity is not in the heap or the new key is not smaller. Otherwise it does one O(1) lookup of `position[identity]` and one sift up.
- `extractMin` swaps the root with the last cell, sets `position[minIdentity] = −1` and sifts down. Call it only when the heap is not empty.
- The main program runs the dry run from section 4. It prints that `extractMin` returns (A, 2) and that the heap becomes D3, C4, B9, E7.

## 6. Using It in Dijkstra's Algorithm

Dijkstra's algorithm finds the shortest distance from a source node to every node of a graph with non negative edge weights. It keeps taking out the node with the smallest known distance and **relaxes** its edges. To relax means that if going through this node gives a neighbour a shorter path, the neighbour's distance is lowered.

With an indexed heap each node has at most one entry. `contains` decides between two cases. A node seen for the first time is inserted. A node that is already waiting gets `decreaseKey`.

**cpp**

```cpp
#include <climits>
#include <iostream>
#include <utility>
#include <vector>
using namespace std;

class IndexedMinHeap {
    vector<int> heap;
    vector<int> position;
    vector<long long> dist;
    int size;

    void swapNodes(int i, int j) {
        swap(heap[i], heap[j]);
        position[heap[i]] = i;
        position[heap[j]] = j;
    }

    void siftUp(int i) {
        while (i > 0) {
            int parent = (i - 1) / 2;
            if (dist[heap[i]] < dist[heap[parent]]) {
                swapNodes(i, parent);
                i = parent;
            } else {
                break;
            }
        }
    }

    void siftDown(int i) {
        while (true) {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < size && dist[heap[left]] < dist[heap[smallest]]) smallest = left;
            if (right < size && dist[heap[right]] < dist[heap[smallest]]) smallest = right;
            if (smallest == i) break;
            swapNodes(i, smallest);
            i = smallest;
        }
    }

public:
    explicit IndexedMinHeap(int n)
        : heap(n), position(n, -1), dist(n, LLONG_MAX), size(0) {}

    bool isEmpty() const { return size == 0; }

    bool contains(int identity) const { return position[identity] != -1; }

    void insert(int identity, long long priority) {
        dist[identity] = priority;
        heap[size] = identity;
        position[identity] = size;
        size++;
        siftUp(size - 1);
    }

    void decreaseKey(int identity, long long newPriority) {
        if (!contains(identity) || newPriority >= dist[identity]) return;
        dist[identity] = newPriority;
        siftUp(position[identity]);
    }

    pair<int, long long> extractMin() {
        int minIdentity = heap[0];
        long long minDist = dist[minIdentity];
        size--;
        swapNodes(0, size);
        position[minIdentity] = -1;
        if (size > 0) siftDown(0);
        return {minIdentity, minDist};
    }
};

vector<long long> dijkstra(int n, const vector<vector<pair<int, int>>>& adj, int src) {
    vector<long long> dist(n, LLONG_MAX);
    IndexedMinHeap pq(n);
    dist[src] = 0;
    pq.insert(src, 0);
    while (!pq.isEmpty()) {
        auto [u, du] = pq.extractMin();
        for (auto [v, w] : adj[u]) {
            long long candidate = du + w;
            if (candidate < dist[v]) {
                dist[v] = candidate;
                if (pq.contains(v)) {
                    pq.decreaseKey(v, candidate);
                } else {
                    pq.insert(v, candidate);
                }
            }
        }
    }
    return dist;
}

int main() {
    int n = 5;
    vector<vector<pair<int, int>>> adj(n);
    adj[0] = {{1, 4}, {2, 1}};
    adj[1] = {{3, 1}};
    adj[2] = {{1, 2}, {3, 5}};
    adj[3] = {{4, 3}};
    vector<long long> dist = dijkstra(n, adj, 0);
    cout << "[";
    for (int i = 0; i < n; i++) {
        if (i > 0) cout << ", ";
        cout << dist[i];
    }
    cout << "]" << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class Main {
    static long[] dijkstra(int n, List<List<int[]>> adj, int src) {
        long[] dist = new long[n];
        Arrays.fill(dist, Long.MAX_VALUE);
        IndexedMinHeap pq = new IndexedMinHeap(n);
        dist[src] = 0;
        pq.insert(src, 0);
        while (!pq.isEmpty()) {
            IndexedMinHeap.Result res = pq.extractMin();
            int u = res.identity;
            long du = res.dist;
            for (int[] edge : adj.get(u)) {
                int v = edge[0];
                int w = edge[1];
                long candidate = du + w;
                if (candidate < dist[v]) {
                    dist[v] = candidate;
                    if (pq.contains(v)) {
                        pq.decreaseKey(v, candidate);
                    } else {
                        pq.insert(v, candidate);
                    }
                }
            }
        }
        return dist;
    }

    public static void main(String[] args) {
        int n = 5;
        List<List<int[]>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        adj.get(0).add(new int[]{1, 4});
        adj.get(0).add(new int[]{2, 1});
        adj.get(1).add(new int[]{3, 1});
        adj.get(2).add(new int[]{1, 2});
        adj.get(2).add(new int[]{3, 5});
        adj.get(3).add(new int[]{4, 3});
        System.out.println(Arrays.toString(dijkstra(n, adj, 0)));
    }
}

class IndexedMinHeap {
    int[] heap;
    int[] position;
    long[] dist;
    int size;

    static class Result {
        int identity;
        long dist;

        Result(int identity, long dist) {
            this.identity = identity;
            this.dist = dist;
        }
    }

    IndexedMinHeap(int n) {
        heap = new int[n];
        position = new int[n];
        Arrays.fill(position, -1);
        dist = new long[n];
        Arrays.fill(dist, Long.MAX_VALUE);
        size = 0;
    }

    boolean isEmpty() {
        return size == 0;
    }

    boolean contains(int identity) {
        return position[identity] != -1;
    }

    void swapNodes(int i, int j) {
        int temp = heap[i];
        heap[i] = heap[j];
        heap[j] = temp;
        position[heap[i]] = i;
        position[heap[j]] = j;
    }

    void siftUp(int i) {
        while (i > 0) {
            int parent = (i - 1) / 2;
            if (dist[heap[i]] < dist[heap[parent]]) {
                swapNodes(i, parent);
                i = parent;
            } else {
                break;
            }
        }
    }

    void siftDown(int i) {
        while (true) {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < size && dist[heap[left]] < dist[heap[smallest]]) smallest = left;
            if (right < size && dist[heap[right]] < dist[heap[smallest]]) smallest = right;
            if (smallest == i) break;
            swapNodes(i, smallest);
            i = smallest;
        }
    }

    void insert(int identity, long priority) {
        dist[identity] = priority;
        heap[size] = identity;
        position[identity] = size;
        size++;
        siftUp(size - 1);
    }

    void decreaseKey(int identity, long newPriority) {
        if (!contains(identity) || newPriority >= dist[identity]) return;
        dist[identity] = newPriority;
        siftUp(position[identity]);
    }

    Result extractMin() {
        int minIdentity = heap[0];
        long minDist = dist[minIdentity];
        size--;
        swapNodes(0, size);
        position[minIdentity] = -1;
        if (size > 0) siftDown(0);
        return new Result(minIdentity, minDist);
    }
}

```

**python**

```python
class IndexedMinHeap:
    def __init__(self, n):
        self.heap = [0] * n
        self.position = [-1] * n
        self.dist = [float('inf')] * n
        self.size = 0

    def is_empty(self):
        return self.size == 0

    def contains(self, identity):
        return self.position[identity] != -1

    def swap_nodes(self, i, j):
        self.heap[i], self.heap[j] = self.heap[j], self.heap[i]
        self.position[self.heap[i]] = i
        self.position[self.heap[j]] = j

    def sift_up(self, i):
        while i > 0:
            parent = (i - 1) // 2
            if self.dist[self.heap[i]] < self.dist[self.heap[parent]]:
                self.swap_nodes(i, parent)
                i = parent
            else:
                break

    def sift_down(self, i):
        while True:
            left = 2 * i + 1
            right = 2 * i + 2
            smallest = i
            if left < self.size and self.dist[self.heap[left]] < self.dist[self.heap[smallest]]:
                smallest = left
            if right < self.size and self.dist[self.heap[right]] < self.dist[self.heap[smallest]]:
                smallest = right
            if smallest == i:
                break
            self.swap_nodes(i, smallest)
            i = smallest

    def insert(self, identity, priority):
        self.dist[identity] = priority
        self.heap[self.size] = identity
        self.position[identity] = self.size
        self.size += 1
        self.sift_up(self.size - 1)

    def decrease_key(self, identity, new_priority):
        if not self.contains(identity) or new_priority >= self.dist[identity]:
            return
        self.dist[identity] = new_priority
        self.sift_up(self.position[identity])

    def extract_min(self):
        min_identity = self.heap[0]
        min_dist = self.dist[min_identity]
        self.size -= 1
        self.swap_nodes(0, self.size)
        self.position[min_identity] = -1
        if self.size > 0:
            self.sift_down(0)
        return min_identity, min_dist


def dijkstra(n, adj, src):
    dist = [float('inf')] * n
    pq = IndexedMinHeap(n)
    dist[src] = 0
    pq.insert(src, 0)
    while not pq.is_empty():
        u, du = pq.extract_min()
        for v, w in adj[u]:
            candidate = du + w
            if candidate < dist[v]:
                dist[v] = candidate
                if pq.contains(v):
                    pq.decrease_key(v, candidate)
                else:
                    pq.insert(v, candidate)
    return dist


if __name__ == "__main__":
    n = 5
    adj = [[] for _ in range(n)]
    adj[0] = [(1, 4), (2, 1)]
    adj[1] = [(3, 1)]
    adj[2] = [(1, 2), (3, 5)]
    adj[3] = [(4, 3)]
    print(dijkstra(n, adj, 0))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class IndexedMinHeap
{
    int[] heap;
    int[] position;
    long[] dist;
    int size;

    public IndexedMinHeap(int n)
    {
        heap = new int[n];
        position = new int[n];
        Array.Fill(position, -1);
        dist = new long[n];
        Array.Fill(dist, long.MaxValue);
        size = 0;
    }

    public bool IsEmpty()
    {
        return size == 0;
    }

    public bool Contains(int identity)
    {
        return position[identity] != -1;
    }

    void SwapNodes(int i, int j)
    {
        (heap[i], heap[j]) = (heap[j], heap[i]);
        position[heap[i]] = i;
        position[heap[j]] = j;
    }

    void SiftUp(int i)
    {
        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (dist[heap[i]] < dist[heap[parent]])
            {
                SwapNodes(i, parent);
                i = parent;
            }
            else
            {
                break;
            }
        }
    }

    void SiftDown(int i)
    {
        while (true)
        {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;
            if (left < size && dist[heap[left]] < dist[heap[smallest]]) smallest = left;
            if (right < size && dist[heap[right]] < dist[heap[smallest]]) smallest = right;
            if (smallest == i) break;
            SwapNodes(i, smallest);
            i = smallest;
        }
    }

    public void Insert(int identity, long priority)
    {
        dist[identity] = priority;
        heap[size] = identity;
        position[identity] = size;
        size++;
        SiftUp(size - 1);
    }

    public void DecreaseKey(int identity, long newPriority)
    {
        if (!Contains(identity) || newPriority >= dist[identity]) return;
        dist[identity] = newPriority;
        SiftUp(position[identity]);
    }

    public (int identity, long dist) ExtractMin()
    {
        int minIdentity = heap[0];
        long minDist = dist[minIdentity];
        size--;
        SwapNodes(0, size);
        position[minIdentity] = -1;
        if (size > 0) SiftDown(0);
        return (minIdentity, minDist);
    }
}

class Program
{
    static long[] Dijkstra(int n, List<List<int[]>> adj, int src)
    {
        long[] dist = new long[n];
        Array.Fill(dist, long.MaxValue);
        var pq = new IndexedMinHeap(n);
        dist[src] = 0;
        pq.Insert(src, 0);
        while (!pq.IsEmpty())
        {
            var (u, du) = pq.ExtractMin();
            foreach (int[] edge in adj[u])
            {
                int v = edge[0];
                int w = edge[1];
                long candidate = du + w;
                if (candidate < dist[v])
                {
                    dist[v] = candidate;
                    if (pq.Contains(v))
                    {
                        pq.DecreaseKey(v, candidate);
                    }
                    else
                    {
                        pq.Insert(v, candidate);
                    }
                }
            }
        }
        return dist;
    }

    static void Main()
    {
        int n = 5;
        var adj = new List<List<int[]>>();
        for (int i = 0; i < n; i++) adj.Add(new List<int[]>());
        adj[0].Add(new int[] { 1, 4 });
        adj[0].Add(new int[] { 2, 1 });
        adj[1].Add(new int[] { 3, 1 });
        adj[2].Add(new int[] { 1, 2 });
        adj[2].Add(new int[] { 3, 5 });
        adj[3].Add(new int[] { 4, 3 });
        long[] dist = Dijkstra(n, adj, 0);
        Console.WriteLine("[" + string.Join(", ", dist) + "]");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strings"
)

type IndexedMinHeap struct {
	heap     []int
	position []int
	dist     []int64
	size     int
}

func newIndexedMinHeap(n int) *IndexedMinHeap {
	h := &IndexedMinHeap{
		heap:     make([]int, n),
		position: make([]int, n),
		dist:     make([]int64, n),
	}
	for i := 0; i < n; i++ {
		h.position[i] = -1
		h.dist[i] = math.MaxInt64
	}
	return h
}

func (h *IndexedMinHeap) isEmpty() bool {
	return h.size == 0
}

func (h *IndexedMinHeap) contains(identity int) bool {
	return h.position[identity] != -1
}

func (h *IndexedMinHeap) swapNodes(i, j int) {
	h.heap[i], h.heap[j] = h.heap[j], h.heap[i]
	h.position[h.heap[i]] = i
	h.position[h.heap[j]] = j
}

func (h *IndexedMinHeap) siftUp(i int) {
	for i > 0 {
		parent := (i - 1) / 2
		if h.dist[h.heap[i]] < h.dist[h.heap[parent]] {
			h.swapNodes(i, parent)
			i = parent
		} else {
			break
		}
	}
}

func (h *IndexedMinHeap) siftDown(i int) {
	for {
		left := 2*i + 1
		right := 2*i + 2
		smallest := i
		if left < h.size && h.dist[h.heap[left]] < h.dist[h.heap[smallest]] {
			smallest = left
		}
		if right < h.size && h.dist[h.heap[right]] < h.dist[h.heap[smallest]] {
			smallest = right
		}
		if smallest == i {
			break
		}
		h.swapNodes(i, smallest)
		i = smallest
	}
}

func (h *IndexedMinHeap) insert(identity int, priority int64) {
	h.dist[identity] = priority
	h.heap[h.size] = identity
	h.position[identity] = h.size
	h.size++
	h.siftUp(h.size - 1)
}

func (h *IndexedMinHeap) decreaseKey(identity int, newPriority int64) {
	if !h.contains(identity) || newPriority >= h.dist[identity] {
		return
	}
	h.dist[identity] = newPriority
	h.siftUp(h.position[identity])
}

func (h *IndexedMinHeap) extractMin() (int, int64) {
	minIdentity := h.heap[0]
	minDist := h.dist[minIdentity]
	h.size--
	h.swapNodes(0, h.size)
	h.position[minIdentity] = -1
	if h.size > 0 {
		h.siftDown(0)
	}
	return minIdentity, minDist
}

func dijkstra(n int, adj [][][2]int, src int) []int64 {
	dist := make([]int64, n)
	for i := range dist {
		dist[i] = math.MaxInt64
	}
	pq := newIndexedMinHeap(n)
	dist[src] = 0
	pq.insert(src, 0)
	for !pq.isEmpty() {
		u, du := pq.extractMin()
		for _, edge := range adj[u] {
			v, w := edge[0], edge[1]
			candidate := du + int64(w)
			if candidate < dist[v] {
				dist[v] = candidate
				if pq.contains(v) {
					pq.decreaseKey(v, candidate)
				} else {
					pq.insert(v, candidate)
				}
			}
		}
	}
	return dist
}

func main() {
	n := 5
	adj := make([][][2]int, n)
	adj[0] = [][2]int{{1, 4}, {2, 1}}
	adj[1] = [][2]int{{3, 1}}
	adj[2] = [][2]int{{1, 2}, {3, 5}}
	adj[3] = [][2]int{{4, 3}}
	dist := dijkstra(n, adj, 0)
	parts := make([]string, n)
	for i, x := range dist {
		parts[i] = fmt.Sprint(x)
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")
}
```

- `adj[u]` lists the edges of u as pairs (v, w): neighbour v and weight w.
- `candidate = du + w` is the length of the path to v through u. Only a strictly shorter path changes anything.
- A node that already left the heap is never improved, because with non negative weights its distance is already final.
- The main program builds the graph with edges 0→1 (4), 0→2 (1), 2→1 (2), 2→3 (5), 1→3 (1) and 3→4 (3). From source 0 it prints [0, 3, 1, 4, 7].

> **Note:** Prim's minimum spanning tree has the same shape. The key of a node is the lightest edge that connects it to the tree so far, and a lighter edge found later calls decreaseKey.

## 7. Indexed Heap vs Lazy Deletion

The standard heaps in C++ (`priority_queue`), Java (`PriorityQueue`), Python (`heapq`) and C# (`PriorityQueue`) have no decreaseKey. Go's `container/heap` has `heap.Fix(h, i)`. But you must know the index i yourself, and that is exactly the position map idea.

The common workaround is **lazy deletion**. When a shorter distance is found, push a new entry and leave the old one in the heap. When an old **stale** entry reaches the top later, simply skip it.

**cpp**

```cpp
#include <climits>
#include <functional>
#include <iostream>
#include <queue>
#include <utility>
#include <vector>
using namespace std;

vector<long long> dijkstraLazy(int n, const vector<vector<pair<int, int>>>& adj, int src) {
    priority_queue<pair<long long, int>, vector<pair<long long, int>>, greater<>> pq;
    vector<long long> dist(n, LLONG_MAX);
    vector<bool> visited(n, false);
    dist[src] = 0;
    pq.push({0, src});
    while (!pq.empty()) {
        auto [d, u] = pq.top();
        pq.pop();
        if (visited[u]) continue;
        visited[u] = true;
        for (auto [v, w] : adj[u]) {
            if (d + w < dist[v]) {
                dist[v] = d + w;
                pq.push({dist[v], v});
            }
        }
    }
    return dist;
}

int main() {
    int n = 5;
    vector<vector<pair<int, int>>> adj(n);
    adj[0] = {{1, 4}, {2, 1}};
    adj[1] = {{3, 1}};
    adj[2] = {{1, 2}, {3, 5}};
    adj[3] = {{4, 3}};
    vector<long long> dist = dijkstraLazy(n, adj, 0);
    cout << "[";
    for (int i = 0; i < n; i++) {
        if (i > 0) cout << ", ";
        cout << dist[i];
    }
    cout << "]" << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.PriorityQueue;

public class Main {
    static long[] dijkstraLazy(int n, List<List<int[]>> adj, int src) {
        PriorityQueue<long[]> pq = new PriorityQueue<>((a, b) -> Long.compare(a[0], b[0]));
        long[] dist = new long[n];
        Arrays.fill(dist, Long.MAX_VALUE);
        boolean[] visited = new boolean[n];
        dist[src] = 0;
        pq.offer(new long[]{0, src});
        while (!pq.isEmpty()) {
            long[] top = pq.poll();
            long d = top[0];
            int u = (int) top[1];
            if (visited[u]) continue;
            visited[u] = true;
            for (int[] edge : adj.get(u)) {
                int v = edge[0];
                int w = edge[1];
                if (d + w < dist[v]) {
                    dist[v] = d + w;
                    pq.offer(new long[]{dist[v], v});
                }
            }
        }
        return dist;
    }

    public static void main(String[] args) {
        int n = 5;
        List<List<int[]>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        adj.get(0).add(new int[]{1, 4});
        adj.get(0).add(new int[]{2, 1});
        adj.get(1).add(new int[]{3, 1});
        adj.get(2).add(new int[]{1, 2});
        adj.get(2).add(new int[]{3, 5});
        adj.get(3).add(new int[]{4, 3});
        System.out.println(Arrays.toString(dijkstraLazy(n, adj, 0)));
    }
}
```

**python**

```python
import heapq


def dijkstra_lazy(n, adj, src):
    pq = []
    dist = [float('inf')] * n
    visited = [False] * n
    dist[src] = 0
    heapq.heappush(pq, (0, src))
    while pq:
        d, u = heapq.heappop(pq)
        if visited[u]:
            continue
        visited[u] = True
        for v, w in adj[u]:
            if d + w < dist[v]:
                dist[v] = d + w
                heapq.heappush(pq, (dist[v], v))
    return dist


if __name__ == "__main__":
    n = 5
    adj = [[] for _ in range(n)]
    adj[0] = [(1, 4), (2, 1)]
    adj[1] = [(3, 1)]
    adj[2] = [(1, 2), (3, 5)]
    adj[3] = [(4, 3)]
    print(dijkstra_lazy(n, adj, 0))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static long[] DijkstraLazy(int n, List<List<int[]>> adj, int src)
    {
        var pq = new PriorityQueue<int, long>();
        long[] dist = new long[n];
        Array.Fill(dist, long.MaxValue);
        bool[] visited = new bool[n];
        dist[src] = 0;
        pq.Enqueue(src, 0);
        while (pq.TryDequeue(out int u, out long d))
        {
            if (visited[u]) continue;
            visited[u] = true;
            foreach (int[] edge in adj[u])
            {
                int v = edge[0];
                int w = edge[1];
                if (d + w < dist[v])
                {
                    dist[v] = d + w;
                    pq.Enqueue(v, dist[v]);
                }
            }
        }
        return dist;
    }

    static void Main()
    {
        int n = 5;
        var adj = new List<List<int[]>>();
        for (int i = 0; i < n; i++) adj.Add(new List<int[]>());
        adj[0].Add(new int[] { 1, 4 });
        adj[0].Add(new int[] { 2, 1 });
        adj[1].Add(new int[] { 3, 1 });
        adj[2].Add(new int[] { 1, 2 });
        adj[2].Add(new int[] { 3, 5 });
        adj[3].Add(new int[] { 4, 3 });
        long[] dist = DijkstraLazy(n, adj, 0);
        Console.WriteLine("[" + string.Join(", ", dist) + "]");
    }
}
```

**go**

```go
package main

import (
	"container/heap"
	"fmt"
	"math"
	"strings"
)

type entry struct {
	d int64
	u int
}

type entryHeap []entry

func (e entryHeap) Len() int           { return len(e) }
func (e entryHeap) Less(i, j int) bool { return e[i].d < e[j].d }
func (e entryHeap) Swap(i, j int)      { e[i], e[j] = e[j], e[i] }
func (e *entryHeap) Push(x interface{})        { *e = append(*e, x.(entry)) }
func (e *entryHeap) Pop() interface{} {
	old := *e
	top := old[len(old)-1]
	*e = old[:len(old)-1]
	return top
}

func dijkstraLazy(n int, adj [][][2]int, src int) []int64 {
	pq := &entryHeap{}
	dist := make([]int64, n)
	for i := range dist {
		dist[i] = math.MaxInt64
	}
	visited := make([]bool, n)
	dist[src] = 0
	heap.Push(pq, entry{0, src})
	for pq.Len() > 0 {
		top := heap.Pop(pq).(entry)
		d, u := top.d, top.u
		if visited[u] {
			continue
		}
		visited[u] = true
		for _, edge := range adj[u] {
			v, w := edge[0], edge[1]
			if d+int64(w) < dist[v] {
				dist[v] = d + int64(w)
				heap.Push(pq, entry{dist[v], v})
			}
		}
	}
	return dist
}

func main() {
	n := 5
	adj := make([][][2]int, n)
	adj[0] = [][2]int{{1, 4}, {2, 1}}
	adj[1] = [][2]int{{3, 1}}
	adj[2] = [][2]int{{1, 2}, {3, 5}}
	adj[3] = [][2]int{{4, 3}}
	dist := dijkstraLazy(n, adj, 0)
	parts := make([]string, n)
	for i, x := range dist {
		parts[i] = fmt.Sprint(x)
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")
}
```

The `visited` check does the job that `position[]` does in an indexed heap. A node is finished the first time it is popped, so every later entry for it is stale and gets skipped. On the graph above it also prints [0, 3, 1, 4, 7].

| Aspect | Lazy deletion | Indexed heap |
|---|---|---|
| Shorter path found | Push a new entry | decreaseKey on the one entry |
| Entries per node | Can be many, stale ones skipped | At most one |
| Heap size | Up to O(E) | At most V |
| Code | Short, uses the built in heap | Own heap with position[] |
| Dijkstra time | O((V + E) log V) | O((V + E) log V) |

Both give the same distances. Lazy deletion is O(E log E). Since E ≤ V² we get log E ≤ 2 log V, so that is also O(E log V). Most interview solutions use it. The indexed heap wins when memory is tight or the heap must hold exactly one entry per item.

## 8. Time and Space Complexity

Every operation walks at most one path of the tree, whose height is about log₂ n. The position map adds only O(1) work per swap.

| Operation | Time | Space | Why |
|---|---|---|---|
| contains, read minimum | O(1) | O(1) | One array read |
| insert | O(log n) | O(1) | One sift up |
| decreaseKey | O(log n) | O(1) | O(1) lookup, then one sift up |
| extractMin | O(log n) | O(1) | One swap, then one sift down |
| decreaseKey on a plain heap | O(n) | O(1) | Linear scan to find the element |
| Whole structure | none | O(n) | heap[], position[] and dist[] of size n |

decreaseKey is the only operation that changes. It is O(n) on a plain heap and O(log n) here. Everything else costs the same as in a plain heap.

The space is three arrays of size n, so O(n). The price over a plain heap is one extra integer array and two extra writes per swap.

## 9. Common Mistakes

These are the bugs beginners hit most often with indexed heaps.

- **Swapping without updating position[].** The heap still looks valid, but the next decreaseKey sifts the wrong element. Fix: every move goes through `swapNodes`, which updates both arrays.
- **Calling insert for an element already in the heap.** The same identity then sits in two cells and `position[]` points to only one. Fix: check `contains(id)` and call decreaseKey instead.
- **Calling decreaseKey with a bigger key.** Sifting up does nothing, so a bigger key stays too high and breaks the heap rule. Fix: return early when the new key is not smaller, or sift down for an increase.
- **Forgetting position[id] = −1 after extractMin.** `contains` then says yes for a removed element and decreaseKey works on a stale index. Fix: mark the removed identity with −1.
- **Comparing identities instead of keys.** Writing `heap[i] < heap[parent]` compares names, not priorities. Fix: always compare `dist[heap[i]]`.
- **Calling extractMin on an empty heap.** It reads `heap[0]`, which does not exist. Fix: check `isEmpty()` first.

## 10. When To Use It

Look for these signals in the problem statement.

- You need the smallest (or largest) item again and again, like a normal priority queue.
- The priority of an item that is **still waiting** can change. Usually it gets better.
- Each item has a small integer id like a node number. Then `position[]` can be a plain array.
- You want at most one entry per item, or the heap must stay small.

![Decision chart. If priorities never change use a plain heap. If they change and you need one entry per item or tight memory use an indexed heap. Otherwise use lazy deletion](images/heaps-indexed-heap/11-when-to-use-fbeaf13f.png)

*First ask whether priorities change. Then ask whether one entry per item matters.*

### Classic Problems

- Dijkstra's shortest path (the main use, shown above)
- Prim's minimum spanning tree in Min Cost to Connect All Points (LeetCode 1584)
- Network Delay Time (LeetCode 743) with Dijkstra
- Path With Minimum Effort (LeetCode 1631) with Dijkstra on a grid
- Swim in Rising Water (LeetCode 778) with a Dijkstra style search on a grid

All of these are also accepted with lazy deletion on a built in heap. Knowing the indexed heap lets you explain where the O(E log V) bound comes from and write the version with one entry per node.

## 11. Key Takeaways

- An indexed heap is a binary heap plus `position[]`, which stores the current heap index of every identity.
- `heap[]` maps index → identity and `position[]` maps identity → index. They are inverses of each other.
- One `swapNodes` helper updates both arrays. Every sift uses it, so the map is never stale.
- decreaseKey becomes an O(1) lookup plus an O(log n) sift. That is O(log n) instead of O(n). insert and extractMin stay O(log n).
- Removed identities get `position = −1`, which makes `contains` O(1).
- Dijkstra and Prim use it to keep one entry per node. Lazy deletion on a built in heap reaches the same O(E log V) with up to O(E) entries.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Network Delay Time](https://leetcode.com/problems/network-delay-time/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/network-delay-time.md) |
| 2 | [Path With Minimum Effort](https://leetcode.com/problems/path-with-minimum-effort/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/path-with-minimum-effort.md) |
| 3 | [Swim in Rising Water](https://leetcode.com/problems/swim-in-rising-water/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/swim-in-rising-water.md) |
