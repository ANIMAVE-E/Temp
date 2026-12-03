# Introduction to Deque Operations

*Deque › Deque Operations*

> The full set of deque operations, their O(1) cost, and how a deque is built.

Source: https://algorithmxlr8.io/dsa-topic/deque-deque-operations

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/deque-deque-operations-4fe134b128ea0464978b.mp4)

[![Video lesson](images/deque-deque-operations/video-poster.webp)](https://media.algorithmxlr8.io/dsa/deque-deque-operations-4fe134b128ea0464978b.mp4)

## Introduction

A **deque** (say "deck") is a **double ended queue**. It is a list where you can add and remove items at both ends. The first item is the **front** and the last item is the **back**.

Think of a queue at a railway ticket counter. People normally join at the back and leave from the front. Now imagine the clerk can also call someone from the back, and a senior citizen may be put straight at the front. That counter line is a deque.

A stack only works at one end and a queue adds at one end and removes at the other. A deque does both jobs, and every end operation costs **O(1)**. Sliding window maximum, BFS on graphs with 0 and 1 weights and many design questions are built on it.

By the end you will be able to use a deque in five languages and build one yourself.

![A deque holding 5, 10 and 30. The front end and the back end both allow push and pop. The middle is not touched](images/deque-deque-operations/01-overview-510e2da9.png)

*A deque works only at its two ends, and each operation is O(1).*

## 1. The Problem It Solves

Say you keep the values 5, 10, 30 in a plain array or list. Adding a new value at the end is cheap. Now you want to add 1 at the **front**.

### The Naive Way

An array keeps its items in slots 0, 1, 2 and so on. To put 1 into slot 0, every item must first move one slot to the right. Here 30, 10 and 5 each move once.

![Array after adding 1 at index 0. The values 5, 10 and 30 each shifted one place right to indices 1, 2 and 3](images/deque-deque-operations/02-naive-shift-c6b042ca.png)

*Adding at the front of an array shifts every item: 3 moves for 3 items.*

Removing from the front has the same problem. Every item after slot 0 moves one slot left to fill the gap. In code this is `list.insert(0, x)` or `list.pop(0)` in Python and `add(0, x)` or `remove(0)` on a Java `ArrayList`.

### Why the Naive Way Is Slow

With n items one front operation costs n moves. That is **O(n)**. If you do 100,000 front inserts one after another, the moves add up to about 5 billion.

We want something that is as cheap at the front as it is at the back.

## 2. The Core Idea

The array was slow because the items had to move. A deque never moves its items. It moves a **marker** instead.

A marker is just a number or a pointer that remembers where the front is, and another one for the back. To add at the front we step the front marker one place and write the new value there. Nothing else changes.

![Adding 1 at the front. A plain array shifts every item and costs O(n). A deque moves the front marker and costs O(1)](images/deque-deque-operations/03-core-idea-5280a975.png)

*The array moves n items. The deque moves one marker.*

> 💡 **Never shift the items. Move the front or back marker instead.** Then every end operation touches exactly one slot.

Why does this always work? The order of the items comes from the markers, not from slot 0. Whatever slot the front marker points to is the first item. So one marker update plus one read or write is enough. That is a fixed amount of work, which is O(1) for any size.

## 3. The Four Core Operations

Two operations add an item and two remove one. The only choice you make is **which end** you work on.

- **Push front**: add an item at the front.
- **Push back**: add an item at the back.
- **Pop front**: remove the front item and give it back.
- **Pop back**: remove the back item and give it back.

![A deque has a front end with push front and pop front, and a back end with push back and pop back](images/deque-deque-operations/04-four-ops-c782a8d1.png)

*Each end has its own push and pop.*

Every language names these a little differently. The table shows the real names.

| Operation | C++ `deque` | Java `ArrayDeque` | Python `deque` | C# `LinkedList` | Go `list` |
|---|---|---|---|---|---|
| Push front | `push_front(x)` | `addFirst(x)` | `appendleft(x)` | `AddFirst(x)` | `PushFront(x)` |
| Push back | `push_back(x)` | `addLast(x)` | `append(x)` | `AddLast(x)` | `PushBack(x)` |
| Pop front | `pop_front()` | `pollFirst()` | `popleft()` | `RemoveFirst()` | `Remove(Front())` |
| Pop back | `pop_back()` | `pollLast()` | `pop()` | `RemoveLast()` | `Remove(Back())` |

C# and Go have no class named deque. In C# the doubly linked `LinkedList` does the job. In Go it is `container/list`. Both give O(1) work at the two ends.

The program below runs the same seven operations in each language. It pushes 10 and 20 at the back and 5 at the front. Then it pops the back, pushes 1 at the front and 30 at the back, and pops the front.

**cpp**

```cpp
#include <iostream>
#include <deque>
using namespace std;

int main() {
    deque<int> dq;
    dq.push_back(10);
    dq.push_back(20);
    dq.push_front(5);
    int b = dq.back();
    dq.pop_back();
    cout << "popBack: " << b << endl;
    dq.push_front(1);
    dq.push_back(30);
    int f = dq.front();
    dq.pop_front();
    cout << "popFront: " << f << endl;
    cout << "front: " << dq.front() << ", back: " << dq.back() << ", size: " << dq.size() << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class Main {
    public static void main(String[] args) {
        Deque<Integer> dq = new ArrayDeque<>();
        dq.addLast(10);
        dq.addLast(20);
        dq.addFirst(5);
        System.out.println("popBack: " + dq.pollLast());
        dq.addFirst(1);
        dq.addLast(30);
        System.out.println("popFront: " + dq.pollFirst());
        System.out.println("front: " + dq.peekFirst() + ", back: " + dq.peekLast() + ", size: " + dq.size());
    }
}
```

**python**

```python
from collections import deque


def main():
    dq = deque()
    dq.append(10)
    dq.append(20)
    dq.appendleft(5)
    print("popBack:", dq.pop())
    dq.appendleft(1)
    dq.append(30)
    print("popFront:", dq.popleft())
    print(f"front: {dq[0]}, back: {dq[-1]}, size: {len(dq)}")


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        LinkedList<int> dq = new LinkedList<int>();
        dq.AddLast(10);
        dq.AddLast(20);
        dq.AddFirst(5);
        int b = dq.Last.Value;
        dq.RemoveLast();
        Console.WriteLine("popBack: " + b);
        dq.AddFirst(1);
        dq.AddLast(30);
        int f = dq.First.Value;
        dq.RemoveFirst();
        Console.WriteLine("popFront: " + f);
        Console.WriteLine("front: " + dq.First.Value + ", back: " + dq.Last.Value + ", size: " + dq.Count);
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

func main() {
	dq := list.New()
	dq.PushBack(10)
	dq.PushBack(20)
	dq.PushFront(5)
	fmt.Println("popBack:", dq.Remove(dq.Back()))
	dq.PushFront(1)
	dq.PushBack(30)
	fmt.Println("popFront:", dq.Remove(dq.Front()))
	fmt.Printf("front: %v, back: %v, size: %d\n", dq.Front().Value, dq.Back().Value, dq.Len())
}
```

Every version prints `popBack: 20`, then `popFront: 1`, then `front: 5, back: 30, size: 3`.

> **Note:** In C++ `pop_front()` and `pop_back()` return nothing. Read `front()` or `back()` first, then pop. C# `RemoveFirst()` also returns nothing, so read `First.Value` before it.

## 4. Peeking Size and Empty Checks

Sometimes you only want to look at an end without removing it. This is called a **peek**. You may also want to know how many items are stored.

- **Peek front**: read the front item and leave it in place.
- **Peek back**: read the back item and leave it in place.
- **Size**: the number of items stored.
- **Is empty**: true when there are no items.

![Deque 5, 10, 30. Peek front reads 5 and peek back reads 30. The size is 3 and nothing is removed](images/deque-deque-operations/05-peek-d8f90490.png)

*A peek reads an end and removes nothing.*

| Operation | C++ | Java | Python | C# | Go |
|---|---|---|---|---|---|
| Peek front | `front()` | `peekFirst()` | `dq[0]` | `First.Value` | `Front().Value` |
| Peek back | `back()` | `peekLast()` | `dq[-1]` | `Last.Value` | `Back().Value` |
| Size | `size()` | `size()` | `len(dq)` | `Count` | `Len()` |
| Is empty | `empty()` | `isEmpty()` | `not dq` | `Count == 0` | `Len() == 0` |

In our example deque 5, 10, 30 the front peek gives 5. The back peek gives 30 and the size is 3.

### What Happens on an Empty Deque

A pop or a peek on an empty deque is the most common deque bug. Each language reacts in its own way.

| Language | Pop or peek on empty |
|---|---|
| C++ | Undefined behaviour. The program may crash or read garbage |
| Java | `pollFirst()` and `peekFirst()` return `null`. `removeFirst()` throws |
| Python | `popleft()` and `dq[0]` raise `IndexError` |
| C# | `RemoveFirst()` throws. `First` is `null` |
| Go | `Front()` returns `nil`. Passing `nil` to `Remove` panics |

> 💡 **Check that the deque is not empty before every pop or peek.**

## 5. How a Deque Is Built

You rarely build a deque yourself. Still, knowing what is inside tells you why each end costs O(1). There are two classic ways.

### Doubly Linked List

A **node** holds a value and two links. `prev` points to the node before it and `next` to the node after it. The deque keeps a **head** link to the first node and a **tail** link to the last one.

![Doubly linked list 5, 10, 30. Head is 5 and tail is 30. Each node links both ways and null sits past each end](images/deque-deque-operations/06-linked-list-ecb9baa3.png)

*The head and the tail give direct access to both ends.*

Push front makes a new node and links it before the head. Then the head moves to it. Pop back moves the tail to its `prev` node. Each is a few link updates, so it is O(1) with no shifting.

### Circular Array

A **circular array** is a plain array of fixed size that we treat as a ring. After the last slot comes slot 0 again. The size of the array is its **capacity**.

We store two numbers. `front` is the index of the first item and `count` is how many items are stored. The back item sits at `(front + count − 1) % capacity`. The `%` (modulo) is what makes the index wrap around the ring.

| Operation | Slot used | Then |
|---|---|---|
| Push front | move `front` to `(front − 1 + capacity) % capacity` | write x there and add 1 to `count` |
| Push back | `(front + count) % capacity` | write x there and add 1 to `count` |
| Pop front | `front` | move `front` to `(front + 1) % capacity` and take 1 from `count` |
| Pop back | `(front + count − 1) % capacity` | take 1 from `count` |

Take capacity 5 with `front = 0`. A push front must step back from slot 0. Slot −1 does not exist, so the formula wraps it to slot 4.

![Push front with front at 0 and capacity 5 gives front = (0 − 1 + 5) % 5 = 4](images/deque-deque-operations/07-wrap-0df6d4eb.png)

*Stepping back from slot 0 wraps to the last slot.*

> **Note:** Write `(front − 1 + capacity) % capacity`, not `(front − 1) % capacity`. In C++, Java, C# and Go `−1 % 5` is −1, which is not a valid index. Adding `capacity` first keeps the number positive.

### What Real Libraries Use

- Java `ArrayDeque` is a circular array that grows. When it is full it copies everything into a bigger array.
- C++ `std::deque` keeps many small fixed size blocks plus a table of block addresses. This also gives O(1) access by index.
- Python `collections.deque` is a doubly linked list of blocks. Each block holds 64 items.
- C# `LinkedList` and Go `container/list` are plain doubly linked lists.

A growing array sometimes needs one O(n) copy. That copy is rare, so the average cost per push stays O(1). This is called **amortised O(1)**.

## 6. Step by Step Example

Let us run the circular array by hand. The capacity is 5. We start with `front = 0` and `count = 0`, so the deque is empty.

We run the same seven operations as the program in section 3: `pushBack(10)`, `pushBack(20)`, `pushFront(5)`, `popBack()`, `pushFront(1)`, `pushBack(30)` and `popFront()`.

### Two Pushes at the Back

`pushBack(10)` writes into slot (0 + 0) % 5 = 0. `count` becomes 1. `pushBack(20)` writes into slot (0 + 1) % 5 = 1. `count` becomes 2. The deque is 10, 20.

### Push Front Wraps Around

`pushFront(5)` moves `front` to (0 − 1 + 5) % 5 = 4 and writes 5 there. `count` becomes 3. Reading from slot 4 and wrapping round gives 5, 10, 20.

![Slots 0 to 4 hold 10, 20, empty, empty, 5. front is 4 and the back is slot 1. The deque is 5, 10, 20](images/deque-deque-operations/08-push-front-wraps-0850cc59.png)

*5 lands in the last slot. The front wrapped from 0 to 4.*

### Pop the Back

`popBack()` reads slot (4 + 3 − 1) % 5 = 1. That is 20, and it is returned. `count` becomes 2 and the deque is 5, 10.

![Slot 1 with 20 is popped. front stays 4 and count is 2. The new back is slot 0 with 10. The deque is 5, 10](images/deque-deque-operations/09-pop-back-ff49510d.png)

*Pop back only lowers count. front does not move.*

The value 20 is still in slot 1. We do not clear it. `count` says it is no longer part of the deque, so we draw that slot as empty from now on.

### Push Front Again

`pushFront(1)` moves `front` to (4 − 1 + 5) % 5 = 3 and writes 1 there. `count` becomes 3. The deque is 1, 5, 10.

![Slot 3 now holds 1 as the new front. Slot 4 holds 5 and slot 0 holds 10 as the back. The deque is 1, 5, 10](images/deque-deque-operations/10-push-front-again-8737dc18.png)

*The front marker steps back again from 4 to 3.*

### Push Back Wraps Too

`pushBack(30)` writes into slot (3 + 3) % 5 = 1. It overwrites the old 20. `count` becomes 4 and the deque is 1, 5, 10, 30.

![Slot 1 now holds 30 as the new back. front is 3 and count is 4. The deque is 1, 5, 10, 30](images/deque-deque-operations/11-push-back-wraps-fdd30480.png)

*The back slot is 3 + 3 = 6, which wraps to slot 1.*

### Pop the Front

`popFront()` reads slot 3. That is 1, and it is returned. `front` moves to (3 + 1) % 5 = 4 and `count` becomes 3. The deque is 5, 10, 30.

![Slot 3 with 1 is popped. front moves to 4 and count is 3. The deque is 5, 10, 30 with the back at slot 1](images/deque-deque-operations/12-pop-front-54504694.png)

*Pop front moves the front marker one step forward.*

| Step | Operation | Slot math | front | count | Deque | Returns |
|---|---|---|---|---|---|---|
| 1 | `pushBack(10)` | (0 + 0) % 5 = 0 | 0 | 1 | 10 | none |
| 2 | `pushBack(20)` | (0 + 1) % 5 = 1 | 0 | 2 | 10, 20 | none |
| 3 | `pushFront(5)` | (0 − 1 + 5) % 5 = 4 | 4 | 3 | 5, 10, 20 | none |
| 4 | `popBack()` | (4 + 3 − 1) % 5 = 1 | 4 | 2 | 5, 10 | 20 |
| 5 | `pushFront(1)` | (4 − 1 + 5) % 5 = 3 | 3 | 3 | 1, 5, 10 | none |
| 6 | `pushBack(30)` | (3 + 3) % 5 = 1 | 3 | 4 | 1, 5, 10, 30 | none |
| 7 | `popFront()` | slot 3, then (3 + 1) % 5 = 4 | 4 | 3 | 5, 10, 30 | 1 |

At the end `peekFront()` reads slot 4, which is **5**. `peekBack()` reads slot (4 + 3 − 1) % 5 = 1, which is **30**. The size is **3**. Not a single item was ever shifted.

## 7. Code Implementation

`CircularDeque` builds a deque on a fixed size circular array. The push methods return false when the deque is full. The pop and peek methods return −1 when it is empty, which is safe here because we only store values that are not negative. The `main` function runs the dry run above.

C# uses PascalCase names such as `PushFront`. Python uses snake_case names such as `push_front`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class CircularDeque {
    vector<int> arr;
    int front;
    int count;
    int capacity;

public:
    CircularDeque(int k) : arr(k), front(0), count(0), capacity(k) {}

    bool isEmpty() { return count == 0; }

    bool isFull() { return count == capacity; }

    int size() { return count; }

    bool pushFront(int x) {
        if (isFull()) return false;
        front = (front - 1 + capacity) % capacity;
        arr[front] = x;
        count++;
        return true;
    }

    bool pushBack(int x) {
        if (isFull()) return false;
        arr[(front + count) % capacity] = x;
        count++;
        return true;
    }

    int popFront() {
        if (isEmpty()) return -1;
        int x = arr[front];
        front = (front + 1) % capacity;
        count--;
        return x;
    }

    int popBack() {
        if (isEmpty()) return -1;
        int x = arr[(front + count - 1) % capacity];
        count--;
        return x;
    }

    int peekFront() {
        if (isEmpty()) return -1;
        return arr[front];
    }

    int peekBack() {
        if (isEmpty()) return -1;
        return arr[(front + count - 1) % capacity];
    }
};

int main() {
    CircularDeque dq(5);
    dq.pushBack(10);
    dq.pushBack(20);
    dq.pushFront(5);
    cout << "popBack: " << dq.popBack() << endl;
    dq.pushFront(1);
    dq.pushBack(30);
    cout << "popFront: " << dq.popFront() << endl;
    cout << "front: " << dq.peekFront() << ", back: " << dq.peekBack() << ", size: " << dq.size() << endl;
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        CircularDeque dq = new CircularDeque(5);
        dq.pushBack(10);
        dq.pushBack(20);
        dq.pushFront(5);
        System.out.println("popBack: " + dq.popBack());
        dq.pushFront(1);
        dq.pushBack(30);
        System.out.println("popFront: " + dq.popFront());
        System.out.println("front: " + dq.peekFront() + ", back: " + dq.peekBack() + ", size: " + dq.size());
    }
}

class CircularDeque {
    private int[] arr;
    private int front;
    private int count;
    private int capacity;

    CircularDeque(int k) {
        arr = new int[k];
        front = 0;
        count = 0;
        capacity = k;
    }

    boolean isEmpty() {
        return count == 0;
    }

    boolean isFull() {
        return count == capacity;
    }

    int size() {
        return count;
    }

    boolean pushFront(int x) {
        if (isFull()) return false;
        front = (front - 1 + capacity) % capacity;
        arr[front] = x;
        count++;
        return true;
    }

    boolean pushBack(int x) {
        if (isFull()) return false;
        arr[(front + count) % capacity] = x;
        count++;
        return true;
    }

    int popFront() {
        if (isEmpty()) return -1;
        int x = arr[front];
        front = (front + 1) % capacity;
        count--;
        return x;
    }

    int popBack() {
        if (isEmpty()) return -1;
        int x = arr[(front + count - 1) % capacity];
        count--;
        return x;
    }

    int peekFront() {
        if (isEmpty()) return -1;
        return arr[front];
    }

    int peekBack() {
        if (isEmpty()) return -1;
        return arr[(front + count - 1) % capacity];
    }
}

```

**python**

```python
class CircularDeque:
    def __init__(self, k):
        self.arr = [0] * k
        self.front = 0
        self.count = 0
        self.capacity = k

    def is_empty(self):
        return self.count == 0

    def is_full(self):
        return self.count == self.capacity

    def size(self):
        return self.count

    def push_front(self, x):
        if self.is_full():
            return False
        self.front = (self.front - 1 + self.capacity) % self.capacity
        self.arr[self.front] = x
        self.count += 1
        return True

    def push_back(self, x):
        if self.is_full():
            return False
        self.arr[(self.front + self.count) % self.capacity] = x
        self.count += 1
        return True

    def pop_front(self):
        if self.is_empty():
            return -1
        x = self.arr[self.front]
        self.front = (self.front + 1) % self.capacity
        self.count -= 1
        return x

    def pop_back(self):
        if self.is_empty():
            return -1
        x = self.arr[(self.front + self.count - 1) % self.capacity]
        self.count -= 1
        return x

    def peek_front(self):
        if self.is_empty():
            return -1
        return self.arr[self.front]

    def peek_back(self):
        if self.is_empty():
            return -1
        return self.arr[(self.front + self.count - 1) % self.capacity]


def main():
    dq = CircularDeque(5)
    dq.push_back(10)
    dq.push_back(20)
    dq.push_front(5)
    print("popBack:", dq.pop_back())
    dq.push_front(1)
    dq.push_back(30)
    print("popFront:", dq.pop_front())
    print(f"front: {dq.peek_front()}, back: {dq.peek_back()}, size: {dq.size()}")


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;

class CircularDeque
{
    private int[] arr;
    private int front;
    private int count;
    private int capacity;

    public CircularDeque(int k)
    {
        arr = new int[k];
        front = 0;
        count = 0;
        capacity = k;
    }

    public bool IsEmpty()
    {
        return count == 0;
    }

    public bool IsFull()
    {
        return count == capacity;
    }

    public int Size()
    {
        return count;
    }

    public bool PushFront(int x)
    {
        if (IsFull()) return false;
        front = (front - 1 + capacity) % capacity;
        arr[front] = x;
        count++;
        return true;
    }

    public bool PushBack(int x)
    {
        if (IsFull()) return false;
        arr[(front + count) % capacity] = x;
        count++;
        return true;
    }

    public int PopFront()
    {
        if (IsEmpty()) return -1;
        int x = arr[front];
        front = (front + 1) % capacity;
        count--;
        return x;
    }

    public int PopBack()
    {
        if (IsEmpty()) return -1;
        int x = arr[(front + count - 1) % capacity];
        count--;
        return x;
    }

    public int PeekFront()
    {
        if (IsEmpty()) return -1;
        return arr[front];
    }

    public int PeekBack()
    {
        if (IsEmpty()) return -1;
        return arr[(front + count - 1) % capacity];
    }
}

class Program
{
    static void Main()
    {
        CircularDeque dq = new CircularDeque(5);
        dq.PushBack(10);
        dq.PushBack(20);
        dq.PushFront(5);
        Console.WriteLine("popBack: " + dq.PopBack());
        dq.PushFront(1);
        dq.PushBack(30);
        Console.WriteLine("popFront: " + dq.PopFront());
        Console.WriteLine("front: " + dq.PeekFront() + ", back: " + dq.PeekBack() + ", size: " + dq.Size());
    }
}
```

**go**

```go
package main

import "fmt"

type CircularDeque struct {
	arr      []int
	front    int
	count    int
	capacity int
}

func newCircularDeque(k int) *CircularDeque {
	return &CircularDeque{arr: make([]int, k), front: 0, count: 0, capacity: k}
}

func (d *CircularDeque) isEmpty() bool {
	return d.count == 0
}

func (d *CircularDeque) isFull() bool {
	return d.count == d.capacity
}

func (d *CircularDeque) size() int {
	return d.count
}

func (d *CircularDeque) pushFront(x int) bool {
	if d.isFull() {
		return false
	}
	d.front = (d.front - 1 + d.capacity) % d.capacity
	d.arr[d.front] = x
	d.count++
	return true
}

func (d *CircularDeque) pushBack(x int) bool {
	if d.isFull() {
		return false
	}
	d.arr[(d.front+d.count)%d.capacity] = x
	d.count++
	return true
}

func (d *CircularDeque) popFront() int {
	if d.isEmpty() {
		return -1
	}
	x := d.arr[d.front]
	d.front = (d.front + 1) % d.capacity
	d.count--
	return x
}

func (d *CircularDeque) popBack() int {
	if d.isEmpty() {
		return -1
	}
	x := d.arr[(d.front+d.count-1)%d.capacity]
	d.count--
	return x
}

func (d *CircularDeque) peekFront() int {
	if d.isEmpty() {
		return -1
	}
	return d.arr[d.front]
}

func (d *CircularDeque) peekBack() int {
	if d.isEmpty() {
		return -1
	}
	return d.arr[(d.front+d.count-1)%d.capacity]
}

func main() {
	dq := newCircularDeque(5)
	dq.pushBack(10)
	dq.pushBack(20)
	dq.pushFront(5)
	fmt.Println("popBack:", dq.popBack())
	dq.pushFront(1)
	dq.pushBack(30)
	fmt.Println("popFront:", dq.popFront())
	fmt.Printf("front: %d, back: %d, size: %d\n", dq.peekFront(), dq.peekBack(), dq.size())
}
```

- `front` is the index of the first item and `count` is the number of items. The back index is always worked out from these two.
- `pushFront` first steps `front` back by one with `(front − 1 + capacity) % capacity`. Then it writes the value there.
- `pushBack` writes into `(front + count) % capacity`. That is the first free slot after the back.
- `popFront` reads `arr[front]` and moves `front` one step forward. `popBack` only lowers `count`, because the front does not change.
- `isFull` stops a push from writing over the front item when all slots are used.
- The program prints `popBack: 20`, `popFront: 1` and `front: 5, back: 30, size: 3`. This matches the dry run and the library version in section 3.

## 8. Time and Space Complexity

Every end operation does one index update and one read or write. So the cost does not depend on how many items are stored.

| Operation | Time | Space | Why |
|---|---|---|---|
| Push front or back | O(1) | O(1) | One marker update and one write |
| Pop front or back | O(1) | O(1) | One read and one marker update |
| Peek, size, is empty | O(1) | O(1) | Read a stored value |
| Push into a growing array | Amortised O(1) | O(n) for the copy | A full array is copied once, then many pushes are free |
| Insert or delete in the middle | O(n) | O(1) | Items must shift or the list must be walked |
| Read the item at index i | O(1) array, O(n) linked list | O(1) | An array computes the slot. A list walks to it |

The circular array uses O(capacity) space for the array. A linked list uses O(n) space, one node per item. Each node also stores two extra links.

Python `deque` reads `dq[0]` and `dq[-1]` in O(1), but `dq[i]` near the middle costs O(n). Java `ArrayDeque` has no index method at all. If you need the middle often, a deque is the wrong tool.

## 9. Common Mistakes

These are the bugs beginners hit most often with deques.

- **Popping or peeking an empty deque.** It crashes, throws or returns `null` depending on the language. Fix: check `isEmpty()` first.
- **Expecting `pop_back()` to return the value in C++.** It returns nothing. Fix: read `back()` first and then call `pop_back()`.
- **A negative index on wrap around.** `(front − 1) % capacity` gives −1 in C++, Java, C# and Go. Fix: add `capacity` before taking the modulo.
- **Using a plain list for front removal.** `list.pop(0)` in Python and `remove(0)` on an `ArrayList` are O(n). Fix: use a real deque.
- **Mixing up the ends in Python.** `pop()` removes from the back, not the front. Fix: use `popleft()` for the front.
- **No full check in a fixed circular array.** A push on a full array writes over the front item. Fix: check `isFull()` and refuse the push or grow the array.

## 10. When To Use It

Look for these signals in the problem statement.

- Items are added or removed at **both ends**, not just one.
- You need a queue and a stack at the same time. One example is a window that drops old items from the front and drops weak items from the back.
- Every step touches only the first or the last item. Nothing is needed from the middle.
- A question asks you to **design** a deque or a circular buffer.

![Decision: if you add or remove at both ends and never in the middle, use a deque. Otherwise a stack, queue or another structure fits](images/deque-deque-operations/13-when-to-use-90433af6.png)

*First check for work at both ends, then rule out the middle.*

### Classic Problems

- Design Circular Deque, LeetCode 641 (the code above)
- Design Front Middle Back Queue, LeetCode 1670 (two deques)
- Sliding Window Maximum, LeetCode 239 (monotonic deque)
- Shortest Subarray with Sum at Least K, LeetCode 862 (prefix sums with a deque)
- Jump Game VI, LeetCode 1696 (deque for the best of the last k)

## 11. Key Takeaways

- A deque is a double ended queue. You can push and pop at both the front and the back.
- The four core operations are push front, push back, pop front and pop back. Peek, size and is empty only read.
- Every end operation is O(1) because the deque moves a marker and never shifts items. A growing array makes push amortised O(1).
- Inside it is a doubly linked list or a circular array. The circular array wraps with `(front − 1 + capacity) % capacity`.
- Always check for empty before a pop or a peek. In C++ read `front()` or `back()` before you pop.
- Use a deque when work happens at both ends. If you need the middle, pick another structure.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Design Circular Deque](https://leetcode.com/problems/design-circular-deque/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Deque/design-circular-deque.md) |
| 2 | [Design Front Middle Back Queue](https://leetcode.com/problems/design-front-middle-back-queue/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Deque/design-front-middle-back-queue.md) |
