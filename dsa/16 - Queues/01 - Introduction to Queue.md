# Introduction to Queue

> Understand queue behavior using First In First Out (FIFO) principle

Source: https://algorithmxlr8.io/dsa-topic/queue-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/queue-introduction-48bd43a6a293172486ac.mp4)

[![Video lesson](images/queue-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/queue-introduction-48bd43a6a293172486ac.mp4)

## Introduction

A **queue** is a linear data structure that hands out items in the same order they came in. The first item to join is the first item to leave.

Think of the ticket counter at a railway station. A new person joins at the end of the line. The person at the front gets the ticket and leaves. Nobody jumps the line and nobody is served from the middle.

Queues run printer jobs, CPU task scheduling and customer support calls. In interviews they power breadth first search and level order traversal of trees. Many design questions use them too.

By the end of this doc you will be able to build a queue where every operation costs O(1) and spot the problems that need one.

![A queue 10, 20, 30, 40. 10 is at the front and leaves first. 40 is at the back and joined last](images/queue-introduction/01-overview-bf53c3fa.png)

*Items join at the back and leave from the front.*

## 1. The Problem It Solves

Say a shop gets orders one after another and must handle them in the order they arrived. Orders 5, 15, 25 and 35 are waiting. So order 5 must go first, then 15 and so on.

### The Naive Way

The first idea is to keep the orders in a normal array or list. New orders go at the end. To serve one we remove the item at index 0.

Removing index 0 leaves a gap at the start. Every other item has to move one step left to fill it. With 4 items that is 3 moves for a single removal.

![5 at index 0 is removed and 15, 25 and 35 each move one step left. That is 3 moves](images/queue-introduction/02-naive-shift-bff44623.png)

*Removing from the front of a plain array shifts every other item.*

| Removal | Items before | Moves |
|---|---|---|
| 1 | 5, 15, 25, 35 | 3 |
| 2 | 15, 25, 35 | 2 |
| 3 | 25, 35 | 1 |
| 4 | 35 | 0 |

Serving all 4 orders took 3 + 2 + 1 + 0 = **6 moves**. None of those moves did any real work.

### Why the Naive Way Is Slow

One removal from the front of n items costs n − 1 moves. That is O(n). Serving all n items costs n(n − 1)/2 moves, which is **O(n²)**.

For a hundred thousand orders that is about 5 billion moves. This is exactly what happens with `list.pop(0)` in Python or `remove(0)` on a Java ArrayList.

## 2. The Core Idea

Do not move the items. Move a marker instead.

Keep an index called **`front`** that points at the item to serve next. Keep another index called **`rear`** that points at the last item added.

To serve an item we read `arr[front]` and add 1 to `front`. Nothing else moves. In the picture 5 is served and `front` simply steps from 0 to 1.

![5 at index 0 is done. front now points at index 1 and rear at index 3. No element moved](images/queue-introduction/03-core-idea-d06f22fe.png)

*Dequeue only moves the front index.*

So a queue only ever touches its two ends. New items join at the rear and old items leave from the front. Each operation touches one cell, so it costs O(1).

> 💡 **First In First Out (FIFO)**: add at the back and remove from the front. Track both ends with an index so no item ever has to move.

Why is the order always right? Items join the back in the order they arrive. Nothing can pass another item inside the queue. So the item at the front is always the oldest one still waiting.

A **stack** is the opposite. It follows Last In First Out (LIFO) and serves the newest item first, like a pile of plates.

## 3. Queue Operations

A queue has four basic operations. We will try each one on an empty queue.

- **Enqueue(x)**: add `x` at the back.
- **Dequeue()**: remove the front item and return it.
- **Peek()**: return the front item without removing it. Some libraries call it front.
- **isEmpty()**: return true when the queue holds no items.

### Enqueue

Enqueue 5 into the empty queue. 5 is the only item, so it is both the front and the back.

Enqueue 15 and it joins behind 5. Enqueue 25 and it joins behind 15. The front is still 5 and the back is now 25.

![Queue 5, 15, 25. front points at 5 and back points at 25, which was just added](images/queue-introduction/04-enqueue-c36ce9a7.png)

*After three enqueues the queue is 5, 15, 25.*

### Dequeue and Peek

Dequeue removes 5 because it came first. The front moves to 15 and the back stays at 25.

Peek now returns 15 but does not remove it. The queue is still 15, 25, so isEmpty returns false.

![5 is removed by dequeue. 15 is the new front and peek returns 15. 25 is the back](images/queue-introduction/05-dequeue-c1723d83.png)

*Dequeue returns 5. Peek then shows 15 and leaves it in place.*

| Operation | Queue after (front to back) | Returns |
|---|---|---|
| enqueue(5) | 5 | nothing |
| enqueue(15) | 5, 15 | nothing |
| enqueue(25) | 5, 15, 25 | nothing |
| dequeue() | 15, 25 | 5 |
| peek() | 15, 25 | 15 |
| isEmpty() | 15, 25 | false |

> **Note:** Dequeue or peek on an empty queue is an error called **underflow**. Enqueue into a full queue of fixed size is called **overflow**. Check before you call.

## 4. Array Queue and Wasted Space

Now let us store the queue in a plain array of fixed size. The **capacity** is the number of slots in the array. Here it is 4.

Start with `front = 0` and `rear = −1`. Enqueue adds 1 to `rear` and writes the value there. Dequeue reads `arr[front]` and adds 1 to `front`.

Enqueue 10, 20, 30 and 40. Now `rear = 3`, which is the last index. Dequeue twice. 10 and 20 leave and `front` becomes 2.

![Slots 0 and 1 are free but wasted. front is 2 at value 30 and rear is 3 at value 40. enqueue(50) fails](images/queue-introduction/06-wasted-space-9213f35e.png)

*Slots 0 and 1 are free, yet the plain array queue cannot use them.*

Now try to enqueue 50. `rear + 1` is 4, which is outside the array. The queue reports full even though slots 0 and 1 are empty. Those slots can never be used again.

Shifting everything back to the start would fix it. But that is the O(n) cost we wanted to avoid.

## 5. Circular Array Queue

The fix is to treat the array as a circle. When an index steps past the last slot it wraps back to slot 0.

The modulo operator `%` does the wrap. It gives the remainder after division. The next index after `i` is `(i + 1) % capacity`.

With capacity 4 the indices go 0, 1, 2, 3 and then (3 + 1) % 4 = 0 again.

![Slots 0, 1, 2 and 3 in a ring. From slot 3 the next index is (3 + 1) % 4 = 0](images/queue-introduction/07-circular-4eb65a1b.png)

*After the last slot the index wraps back to 0.*

Both `front` and `rear` move this way. So slots freed by dequeue get reused by later enqueues.

### Full or Empty

In a circle the two indices alone cannot tell a full queue from an empty one. Both can leave `front` one step after `rear`. So we also keep `size`, the number of items stored right now.

- The queue is empty when `size == 0`.
- The queue is full when `size == capacity`.
- Enqueue adds 1 to `size` and dequeue takes 1 away.

> 💡 Next index = **(index + 1) % capacity** for both `front` and `rear`. Keep a `size` count so that full and empty never look the same.

## 6. Step by Step Example

Let us run a circular queue with `capacity = 4`. It starts with `front = 0`, `rear = −1` and `size = 0`.

### Add Three Items

Enqueue 10. `rear` becomes (−1 + 1) % 4 = 0, so 10 goes into slot 0. In the same way 20 goes into slot 1 and 30 into slot 2.

Now `front = 0`, `rear = 2` and `size = 3`.

![Slots 0, 1, 2 hold 10, 20, 30. front is 0 and rear is 2. Slot 3 is free. size is 3](images/queue-introduction/08-dry-enqueue-three-20387e06.png)

*After three enqueues: front = 0, rear = 2 and size = 3.*

### Remove Two Items

Dequeue returns `arr[0]`, which is 10. `front` becomes 1 and `size` becomes 2.

Dequeue again returns 20. Now `front = 2` and `size = 1`. Both `front` and `rear` point at slot 2.

Slots 0 and 1 still hold the old numbers in memory. They are no longer part of the queue, so we treat them as free.

![Slots 0 and 1 are free after 10 and 20 were dequeued. Slot 2 holds 30 with front and rear both at 2](images/queue-introduction/09-dry-dequeue-two-301359e1.png)

*Two dequeues returned 10 and 20. Only 30 is left.*

### Wrap Around

Enqueue 40. `rear` becomes 3 and 40 goes into slot 3.

Enqueue 50. `rear` becomes (3 + 1) % 4 = 0, so 50 goes into slot 0. The plain array queue failed at exactly this point. The circular one reuses the free slot.

![rear wraps to slot 0, which now holds 50. Slot 1 is free. front is 2 at 30 and slot 3 holds 40](images/queue-introduction/10-dry-wrap-ac347e38.png)

*rear wraps from 3 to 0 and 50 reuses slot 0.*

### Fill the Queue

Enqueue 60. `rear` becomes 1 and 60 goes into slot 1. Now `size = 4`, which equals the capacity.

Enqueue 70 is refused because the queue is full.

![All four slots are used: 50, 60, 30, 40. rear is 1 and front is 2. size equals capacity so enqueue(70) is refused](images/queue-introduction/11-dry-full-e67990e6.png)

*The queue is full with 30, 40, 50, 60 in FIFO order.*

### Empty the Queue

Peek returns `arr[2]`, which is 30. Then four dequeues return 30, 40, 50 and 60. `front` reads slots 2, 3, 0 and 1 and ends at 2.

| Step | Operation | front | rear | size | Slots 0 to 3 | Result |
|---|---|---|---|---|---|---|
| 0 | start | 0 | −1 | 0 | free, free, free, free | none |
| 1 | enqueue(10) | 0 | 0 | 1 | 10, free, free, free | added |
| 2 | enqueue(20) | 0 | 1 | 2 | 10, 20, free, free | added |
| 3 | enqueue(30) | 0 | 2 | 3 | 10, 20, 30, free | added |
| 4 | dequeue() | 1 | 2 | 2 | free, 20, 30, free | 10 |
| 5 | dequeue() | 2 | 2 | 1 | free, free, 30, free | 20 |
| 6 | enqueue(40) | 2 | 3 | 2 | free, free, 30, 40 | added |
| 7 | enqueue(50) | 2 | 0 | 3 | 50, free, 30, 40 | added, wrapped |
| 8 | enqueue(60) | 2 | 1 | 4 | 50, 60, 30, 40 | added |
| 9 | enqueue(70) | 2 | 1 | 4 | 50, 60, 30, 40 | refused, full |
| 10 | peek() | 2 | 1 | 4 | 50, 60, 30, 40 | 30 |
| 11 | dequeue() | 3 | 1 | 3 | 50, 60, free, 40 | 30 |
| 12 | dequeue() | 0 | 1 | 2 | 50, 60, free, free | 40 |
| 13 | dequeue() | 1 | 1 | 1 | free, 60, free, free | 50 |
| 14 | dequeue() | 2 | 1 | 0 | free, free, free, free | 60 |

Items left in the order 10, 20, 30, 40, 50 and 60. That is the exact order they arrived. It holds even though 50 and 60 sit in slots before 30.

**FIFO held and no item ever moved.** Every step changed one index, one slot and the size.

## 7. Linked List Queue

A **linked list** is a chain of nodes. Each **node** holds a value and a pointer called `next` to the node after it. The last node points to null.

A queue built on a linked list keeps two pointers. `head` is the front node, where dequeue happens. `tail` is the back node, where enqueue happens.

![Linked list 10 to 20 to 30 to null. head points at 10 as the front and tail points at 30 as the back](images/queue-introduction/12-linked-list-ca800f0e.png)

*head is the front and tail is the back of the queue.*

### Enqueue at the Tail

Make a new node. If the queue is not empty, set the old tail's `next` to the new node. Then move `tail` to the new node.

If the queue was empty, the new node is also the head.

### Dequeue at the Head

Read the head's value and move `head` to `head.next`.

If `head` becomes null the queue is now empty. So set `tail` to null as well.

Take the chain in the picture. Dequeue returns 10 and `head` moves to 20. Enqueue 40 links it after 30 and `tail` moves to 40. Peek now returns 20.

| Point | Circular array | Linked list |
|---|---|---|
| Size | Fixed capacity | Grows as needed |
| Memory per item | One slot | Value plus a pointer |
| Can be full | Yes, when size = capacity | Only if memory runs out |
| Speed in practice | Faster, slots sit side by side | Slower, nodes are scattered |

> **Note:** The classic bug is forgetting to reset `tail` when the last node leaves. The next enqueue would then link to a node that is no longer in the queue.

## 8. Code Implementation

`ArrayQueue` is the circular array queue from the dry run. `enqueue` returns false when the queue is full. `dequeue` and `peek` raise an error on an empty queue. The `main` function runs the steps of section 6 and prints each result.

C# uses PascalCase method names and Python uses `is_empty` in snake_case. Go has no exceptions, so it panics on an empty queue.

### Circular Array Queue

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;

class ArrayQueue {
public:
    vector<int> arr;
    int front, rear, size, capacity;

    ArrayQueue(int capacity) {
        this->capacity = capacity;
        arr.assign(capacity, 0);
        front = 0;
        rear = -1;
        size = 0;
    }

    bool isEmpty() {
        return size == 0;
    }

    bool enqueue(int x) {
        if (size == capacity) {
            return false;
        }
        rear = (rear + 1) % capacity;
        arr[rear] = x;
        size++;
        return true;
    }

    int dequeue() {
        if (isEmpty()) {
            throw runtime_error("Queue empty");
        }
        int val = arr[front];
        front = (front + 1) % capacity;
        size--;
        return val;
    }

    int peek() {
        if (isEmpty()) {
            throw runtime_error("Queue empty");
        }
        return arr[front];
    }
};

int main() {
    ArrayQueue q(4);
    q.enqueue(10);
    q.enqueue(20);
    q.enqueue(30);
    cout << "dequeue: " << q.dequeue() << endl;
    cout << "dequeue: " << q.dequeue() << endl;
    q.enqueue(40);
    q.enqueue(50);
    q.enqueue(60);
    if (!q.enqueue(70)) {
        cout << "enqueue 70 refused: queue is full" << endl;
    }
    cout << "peek: " << q.peek() << endl;
    cout << "rest:";
    while (!q.isEmpty()) {
        cout << " " << q.dequeue();
    }
    cout << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static class ArrayQueue {
        int[] arr;
        int front, rear, size, capacity;

        ArrayQueue(int capacity) {
            this.capacity = capacity;
            arr = new int[capacity];
            front = 0;
            rear = -1;
            size = 0;
        }

        boolean isEmpty() {
            return size == 0;
        }

        boolean enqueue(int x) {
            if (size == capacity) {
                return false;
            }
            rear = (rear + 1) % capacity;
            arr[rear] = x;
            size++;
            return true;
        }

        int dequeue() {
            if (isEmpty()) {
                throw new RuntimeException("Queue empty");
            }
            int val = arr[front];
            front = (front + 1) % capacity;
            size--;
            return val;
        }

        int peek() {
            if (isEmpty()) {
                throw new RuntimeException("Queue empty");
            }
            return arr[front];
        }
    }

    public static void main(String[] args) {
        ArrayQueue q = new ArrayQueue(4);
        q.enqueue(10);
        q.enqueue(20);
        q.enqueue(30);
        System.out.println("dequeue: " + q.dequeue());
        System.out.println("dequeue: " + q.dequeue());
        q.enqueue(40);
        q.enqueue(50);
        q.enqueue(60);
        if (!q.enqueue(70)) {
            System.out.println("enqueue 70 refused: queue is full");
        }
        System.out.println("peek: " + q.peek());
        StringBuilder rest = new StringBuilder("rest:");
        while (!q.isEmpty()) {
            rest.append(" ").append(q.dequeue());
        }
        System.out.println(rest);
    }
}

```

**python**

```python
class ArrayQueue:
    def __init__(self, capacity):
        self.capacity = capacity
        self.arr = [0] * capacity
        self.front = 0
        self.rear = -1
        self.size = 0

    def is_empty(self):
        return self.size == 0

    def enqueue(self, x):
        if self.size == self.capacity:
            return False
        self.rear = (self.rear + 1) % self.capacity
        self.arr[self.rear] = x
        self.size += 1
        return True

    def dequeue(self):
        if self.is_empty():
            raise RuntimeError("Queue empty")
        val = self.arr[self.front]
        self.front = (self.front + 1) % self.capacity
        self.size -= 1
        return val

    def peek(self):
        if self.is_empty():
            raise RuntimeError("Queue empty")
        return self.arr[self.front]


if __name__ == "__main__":
    q = ArrayQueue(4)
    q.enqueue(10)
    q.enqueue(20)
    q.enqueue(30)
    print("dequeue:", q.dequeue())
    print("dequeue:", q.dequeue())
    q.enqueue(40)
    q.enqueue(50)
    q.enqueue(60)
    if not q.enqueue(70):
        print("enqueue 70 refused: queue is full")
    print("peek:", q.peek())
    rest = []
    while not q.is_empty():
        rest.append(str(q.dequeue()))
    print("rest:", " ".join(rest))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class ArrayQueue
{
    int[] arr;
    int front, rear, size, capacity;

    public ArrayQueue(int capacity)
    {
        this.capacity = capacity;
        arr = new int[capacity];
        front = 0;
        rear = -1;
        size = 0;
    }

    public bool IsEmpty()
    {
        return size == 0;
    }

    public bool Enqueue(int x)
    {
        if (size == capacity)
        {
            return false;
        }
        rear = (rear + 1) % capacity;
        arr[rear] = x;
        size++;
        return true;
    }

    public int Dequeue()
    {
        if (IsEmpty())
        {
            throw new InvalidOperationException("Queue empty");
        }
        int val = arr[front];
        front = (front + 1) % capacity;
        size--;
        return val;
    }

    public int Peek()
    {
        if (IsEmpty())
        {
            throw new InvalidOperationException("Queue empty");
        }
        return arr[front];
    }
}

class Program
{
    static void Main()
    {
        ArrayQueue q = new ArrayQueue(4);
        q.Enqueue(10);
        q.Enqueue(20);
        q.Enqueue(30);
        Console.WriteLine("dequeue: " + q.Dequeue());
        Console.WriteLine("dequeue: " + q.Dequeue());
        q.Enqueue(40);
        q.Enqueue(50);
        q.Enqueue(60);
        if (!q.Enqueue(70))
        {
            Console.WriteLine("enqueue 70 refused: queue is full");
        }
        Console.WriteLine("peek: " + q.Peek());
        List<int> rest = new List<int>();
        while (!q.IsEmpty())
        {
            rest.Add(q.Dequeue());
        }
        Console.WriteLine("rest: " + string.Join(" ", rest));
    }
}

```

**go**

```go
package main

import "fmt"

type ArrayQueue struct {
	arr      []int
	front    int
	rear     int
	size     int
	capacity int
}

func newArrayQueue(capacity int) *ArrayQueue {
	return &ArrayQueue{arr: make([]int, capacity), front: 0, rear: -1, size: 0, capacity: capacity}
}

func (q *ArrayQueue) isEmpty() bool {
	return q.size == 0
}

func (q *ArrayQueue) enqueue(x int) bool {
	if q.size == q.capacity {
		return false
	}
	q.rear = (q.rear + 1) % q.capacity
	q.arr[q.rear] = x
	q.size++
	return true
}

func (q *ArrayQueue) dequeue() int {
	if q.isEmpty() {
		panic("Queue empty")
	}
	val := q.arr[q.front]
	q.front = (q.front + 1) % q.capacity
	q.size--
	return val
}

func (q *ArrayQueue) peek() int {
	if q.isEmpty() {
		panic("Queue empty")
	}
	return q.arr[q.front]
}

func main() {
	q := newArrayQueue(4)
	q.enqueue(10)
	q.enqueue(20)
	q.enqueue(30)
	fmt.Println("dequeue:", q.dequeue())
	fmt.Println("dequeue:", q.dequeue())
	q.enqueue(40)
	q.enqueue(50)
	q.enqueue(60)
	if !q.enqueue(70) {
		fmt.Println("enqueue 70 refused: queue is full")
	}
	fmt.Println("peek:", q.peek())
	fmt.Print("rest:")
	for !q.isEmpty() {
		fmt.Print(" ", q.dequeue())
	}
	fmt.Println()
}

```

- `rear` starts at −1 so that the first enqueue lands in slot (−1 + 1) % capacity = 0.
- `rear = (rear + 1) % capacity` moves `rear` one step and wraps it to 0 after the last slot.
- `front = (front + 1) % capacity` does the same for dequeue. The old value stays in the array but no longer counts.
- `size` decides full and empty. Without it the two indices look the same in both cases.
- The program prints dequeue 10, dequeue 20, the refused enqueue of 70, peek 30 and then 30 40 50 60. That matches the dry run table.

### Linked List Queue

`ListQueue` keeps `head` and `tail` pointers and never gets full. `main` enqueues 10, 20 and 30. Then it dequeues 10, enqueues 40 and empties the queue.

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

class ListQueue {
public:
    struct Node {
        int val;
        Node* next;
        Node(int val) : val(val), next(nullptr) {}
    };

    Node* head = nullptr;
    Node* tail = nullptr;

    ~ListQueue() {
        while (head != nullptr) {
            dequeue();
        }
    }

    bool isEmpty() {
        return head == nullptr;
    }

    void enqueue(int x) {
        Node* node = new Node(x);
        if (tail != nullptr) {
            tail->next = node;
        }
        tail = node;
        if (head == nullptr) {
            head = node;
        }
    }

    int dequeue() {
        if (isEmpty()) {
            throw runtime_error("Queue empty");
        }
        Node* old = head;
        int val = old->val;
        head = head->next;
        if (head == nullptr) {
            tail = nullptr;
        }
        delete old;
        return val;
    }

    int peek() {
        if (isEmpty()) {
            throw runtime_error("Queue empty");
        }
        return head->val;
    }
};

int main() {
    ListQueue q;
    q.enqueue(10);
    q.enqueue(20);
    q.enqueue(30);
    cout << "dequeue: " << q.dequeue() << endl;
    q.enqueue(40);
    cout << "peek: " << q.peek() << endl;
    cout << "rest:";
    while (!q.isEmpty()) {
        cout << " " << q.dequeue();
    }
    cout << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static class ListQueue {
        static class Node {
            int val;
            Node next;

            Node(int val) {
                this.val = val;
            }
        }

        Node head, tail;

        boolean isEmpty() {
            return head == null;
        }

        void enqueue(int x) {
            Node node = new Node(x);
            if (tail != null) {
                tail.next = node;
            }
            tail = node;
            if (head == null) {
                head = node;
            }
        }

        int dequeue() {
            if (isEmpty()) {
                throw new RuntimeException("Queue empty");
            }
            int val = head.val;
            head = head.next;
            if (head == null) {
                tail = null;
            }
            return val;
        }

        int peek() {
            if (isEmpty()) {
                throw new RuntimeException("Queue empty");
            }
            return head.val;
        }
    }

    public static void main(String[] args) {
        ListQueue q = new ListQueue();
        q.enqueue(10);
        q.enqueue(20);
        q.enqueue(30);
        System.out.println("dequeue: " + q.dequeue());
        q.enqueue(40);
        System.out.println("peek: " + q.peek());
        StringBuilder rest = new StringBuilder("rest:");
        while (!q.isEmpty()) {
            rest.append(" ").append(q.dequeue());
        }
        System.out.println(rest);
    }
}

```

**python**

```python
class ListQueue:
    class Node:
        def __init__(self, val):
            self.val = val
            self.next = None

    def __init__(self):
        self.head = None
        self.tail = None

    def is_empty(self):
        return self.head is None

    def enqueue(self, x):
        node = self.Node(x)
        if self.tail is not None:
            self.tail.next = node
        self.tail = node
        if self.head is None:
            self.head = node

    def dequeue(self):
        if self.is_empty():
            raise RuntimeError("Queue empty")
        val = self.head.val
        self.head = self.head.next
        if self.head is None:
            self.tail = None
        return val

    def peek(self):
        if self.is_empty():
            raise RuntimeError("Queue empty")
        return self.head.val


if __name__ == "__main__":
    q = ListQueue()
    q.enqueue(10)
    q.enqueue(20)
    q.enqueue(30)
    print("dequeue:", q.dequeue())
    q.enqueue(40)
    print("peek:", q.peek())
    rest = []
    while not q.is_empty():
        rest.append(str(q.dequeue()))
    print("rest:", " ".join(rest))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class ListQueue
{
    class Node
    {
        public int val;
        public Node next;

        public Node(int val)
        {
            this.val = val;
        }
    }

    Node head, tail;

    public bool IsEmpty()
    {
        return head == null;
    }

    public void Enqueue(int x)
    {
        Node node = new Node(x);
        if (tail != null)
        {
            tail.next = node;
        }
        tail = node;
        if (head == null)
        {
            head = node;
        }
    }

    public int Dequeue()
    {
        if (IsEmpty())
        {
            throw new InvalidOperationException("Queue empty");
        }
        int val = head.val;
        head = head.next;
        if (head == null)
        {
            tail = null;
        }
        return val;
    }

    public int Peek()
    {
        if (IsEmpty())
        {
            throw new InvalidOperationException("Queue empty");
        }
        return head.val;
    }
}

class Program
{
    static void Main()
    {
        ListQueue q = new ListQueue();
        q.Enqueue(10);
        q.Enqueue(20);
        q.Enqueue(30);
        Console.WriteLine("dequeue: " + q.Dequeue());
        q.Enqueue(40);
        Console.WriteLine("peek: " + q.Peek());
        List<int> rest = new List<int>();
        while (!q.IsEmpty())
        {
            rest.Add(q.Dequeue());
        }
        Console.WriteLine("rest: " + string.Join(" ", rest));
    }
}

```

**go**

```go
package main

import "fmt"

type Node struct {
	val  int
	next *Node
}

type ListQueue struct {
	head *Node
	tail *Node
}

func (q *ListQueue) isEmpty() bool {
	return q.head == nil
}

func (q *ListQueue) enqueue(x int) {
	node := &Node{val: x}
	if q.tail != nil {
		q.tail.next = node
	}
	q.tail = node
	if q.head == nil {
		q.head = node
	}
}

func (q *ListQueue) dequeue() int {
	if q.isEmpty() {
		panic("Queue empty")
	}
	val := q.head.val
	q.head = q.head.next
	if q.head == nil {
		q.tail = nil
	}
	return val
}

func (q *ListQueue) peek() int {
	if q.isEmpty() {
		panic("Queue empty")
	}
	return q.head.val
}

func main() {
	q := &ListQueue{}
	q.enqueue(10)
	q.enqueue(20)
	q.enqueue(30)
	fmt.Println("dequeue:", q.dequeue())
	q.enqueue(40)
	fmt.Println("peek:", q.peek())
	fmt.Print("rest:")
	for !q.isEmpty() {
		fmt.Print(" ", q.dequeue())
	}
	fmt.Println()
}

```

- In `enqueue` the check `tail != null` links the new node behind the old tail. The check `head == null` handles the very first node.
- In `dequeue` the line that sets `tail` to null runs only when the last node leaves.
- C++ deletes each removed node so no memory leaks. Java, Python, C# and Go free it on their own through garbage collection.
- The program prints dequeue 10, peek 20 and then 20 30 40.

## 9. Built In Queues

In interviews and real projects you rarely build a queue yourself. Every language ships one that is already tested.

| Language | Type | Enqueue | Dequeue | Peek | Empty check |
|---|---|---|---|---|---|
| C++ | `std::queue` | `push` | `front` then `pop` | `front` | `empty` |
| Java | `ArrayDeque` | `offer` | `poll` | `peek` | `isEmpty` |
| Python | `collections.deque` | `append` | `popleft` | `q[0]` | `len(q) == 0` |
| C# | `Queue` | `Enqueue` | `Dequeue` | `Peek` | `Count == 0` |
| Go | slice | `append` | `q[0]` then `q = q[1:]` | `q[0]` | `len(q) == 0` |

This program enqueues 5, 15 and 25 and then calls each operation once.

**cpp**

```cpp
#include <iostream>
#include <queue>
using namespace std;

int main() {
    queue<int> q;
    q.push(5);
    q.push(15);
    q.push(25);
    int first = q.front();
    q.pop();
    cout << "dequeue: " << first << endl;
    cout << "peek: " << q.front() << endl;
    cout << "isEmpty: " << boolalpha << q.empty() << endl;
    cout << "size: " << q.size() << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.Queue;

public class Main {
    public static void main(String[] args) {
        Queue<Integer> q = new ArrayDeque<>();
        q.offer(5);
        q.offer(15);
        q.offer(25);
        System.out.println("dequeue: " + q.poll());
        System.out.println("peek: " + q.peek());
        System.out.println("isEmpty: " + q.isEmpty());
        System.out.println("size: " + q.size());
    }
}

```

**python**

```python
from collections import deque

if __name__ == "__main__":
    q = deque()
    q.append(5)
    q.append(15)
    q.append(25)
    print("dequeue:", q.popleft())
    print("peek:", q[0])
    print("isEmpty:", str(len(q) == 0).lower())
    print("size:", len(q))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Queue<int> q = new Queue<int>();
        q.Enqueue(5);
        q.Enqueue(15);
        q.Enqueue(25);
        Console.WriteLine("dequeue: " + q.Dequeue());
        Console.WriteLine("peek: " + q.Peek());
        Console.WriteLine("isEmpty: " + (q.Count == 0).ToString().ToLower());
        Console.WriteLine("size: " + q.Count);
    }
}

```

**go**

```go
package main

import "fmt"

func main() {
	q := []int{}
	q = append(q, 5)
	q = append(q, 15)
	q = append(q, 25)
	first := q[0]
	q = q[1:]
	fmt.Println("dequeue:", first)
	fmt.Println("peek:", q[0])
	fmt.Println("isEmpty:", len(q) == 0)
	fmt.Println("size:", len(q))
}

```

- In C++ `pop()` returns nothing. Read `front()` first and then call `pop()`.
- In Java `poll` and `peek` return null on an empty queue. `remove` and `element` throw an exception instead.
- In Python `popleft()` on a deque is O(1). `list.pop(0)` shifts every item and costs O(n).
- Go has no queue type, so a slice does the job. The memory before the front is freed only when a later append copies the slice into a new array.
- The program prints dequeue 5, peek 15, isEmpty false and size 2.

## 10. Types of Queues

The plain queue has a few cousins. Each one changes which end you can use or which item leaves first.

### Simple Queue

This is the queue we built. Add at the back and remove from the front, strictly FIFO.

### Circular Queue

A simple queue stored in a fixed array whose indices wrap around. It reuses freed slots. Audio buffers and network packet buffers use it because their memory size is fixed.

### Deque

A **deque** is a double ended queue, said like "deck". You can add and remove at both ends in O(1). So it can act as a queue and also as a stack.

![Deque 10, 20, 40. addFirst and pollFirst work on the front end and addLast and pollLast on the back end](images/queue-introduction/13-deque-a74f9f4d.png)

*A deque is open at both ends.*

Add 20 at the back, 10 at the front and 40 at the back. The deque is 10, 20, 40. Removing from the front gives 10 and removing from the back gives 40.

The **monotonic deque** in Sliding Window Maximum is built on it. Most other sliding window problems need only two pointers.

### Priority Queue

A **priority queue** does not follow FIFO. The item with the highest priority leaves first, no matter when it arrived. In a **min priority queue** the smallest value has the highest priority.

![Insert 30, 10 and 50. A normal queue gives 30, 10, 50. A min priority queue gives 10, 30, 50](images/queue-introduction/14-priority-74b963aa.png)

*Same inserts, different exit order.*

Insert 30, 10 and 50. A normal queue gives them back as 30, 10, 50. A min priority queue gives 10, 30, 50.

It is usually built on a **heap**, so insert and remove cost O(log n) and not O(1).

Java's `PriorityQueue`, Python's `heapq` and the C# `PriorityQueue` give the smallest first. C++ `priority_queue` gives the largest first, so the code passes the `greater` comparator to flip it.

This program runs the deque example and then the priority queue example. C# uses `LinkedList` as its deque. Go uses `container/list` as the deque and a small `IntHeap` type with `container/heap`.

**cpp**

```cpp
#include <deque>
#include <functional>
#include <iostream>
#include <queue>
#include <vector>
using namespace std;

int main() {
    deque<int> dq;
    dq.push_back(20);
    dq.push_front(10);
    dq.push_back(40);
    cout << "deque:";
    for (int x : dq) {
        cout << " " << x;
    }
    cout << endl;
    cout << "pollFirst: " << dq.front() << endl;
    dq.pop_front();
    cout << "pollLast: " << dq.back() << endl;
    dq.pop_back();
    cout << "left: " << dq.front() << endl;

    priority_queue<int, vector<int>, greater<int>> pq;
    pq.push(30);
    pq.push(10);
    pq.push(50);
    cout << "priority order:";
    while (!pq.empty()) {
        cout << " " << pq.top();
        pq.pop();
    }
    cout << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.PriorityQueue;

public class Main {
    public static void main(String[] args) {
        Deque<Integer> dq = new ArrayDeque<>();
        dq.addLast(20);
        dq.addFirst(10);
        dq.addLast(40);
        StringBuilder line = new StringBuilder("deque:");
        for (int x : dq) {
            line.append(" ").append(x);
        }
        System.out.println(line);
        System.out.println("pollFirst: " + dq.pollFirst());
        System.out.println("pollLast: " + dq.pollLast());
        System.out.println("left: " + dq.peekFirst());

        PriorityQueue<Integer> pq = new PriorityQueue<>();
        pq.add(30);
        pq.add(10);
        pq.add(50);
        StringBuilder order = new StringBuilder("priority order:");
        while (!pq.isEmpty()) {
            order.append(" ").append(pq.poll());
        }
        System.out.println(order);
    }
}

```

**python**

```python
import heapq
from collections import deque

if __name__ == "__main__":
    dq = deque()
    dq.append(20)
    dq.appendleft(10)
    dq.append(40)
    print("deque:", " ".join(str(x) for x in dq))
    print("pollFirst:", dq.popleft())
    print("pollLast:", dq.pop())
    print("left:", dq[0])

    pq = []
    heapq.heappush(pq, 30)
    heapq.heappush(pq, 10)
    heapq.heappush(pq, 50)
    order = []
    while pq:
        order.append(str(heapq.heappop(pq)))
    print("priority order:", " ".join(order))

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
        dq.AddLast(20);
        dq.AddFirst(10);
        dq.AddLast(40);
        Console.WriteLine("deque: " + string.Join(" ", dq));
        int first = dq.First.Value;
        dq.RemoveFirst();
        Console.WriteLine("pollFirst: " + first);
        int last = dq.Last.Value;
        dq.RemoveLast();
        Console.WriteLine("pollLast: " + last);
        Console.WriteLine("left: " + dq.First.Value);

        PriorityQueue<int, int> pq = new PriorityQueue<int, int>();
        pq.Enqueue(30, 30);
        pq.Enqueue(10, 10);
        pq.Enqueue(50, 50);
        List<int> order = new List<int>();
        while (pq.Count > 0)
        {
            order.Add(pq.Dequeue());
        }
        Console.WriteLine("priority order: " + string.Join(" ", order));
    }
}

```

**go**

```go
package main

import (
	"container/heap"
	"container/list"
	"fmt"
)

type IntHeap []int

func (h IntHeap) Len() int           { return len(h) }
func (h IntHeap) Less(i, j int) bool { return h[i] < h[j] }
func (h IntHeap) Swap(i, j int)      { h[i], h[j] = h[j], h[i] }

func (h *IntHeap) Push(x interface{}) {
	*h = append(*h, x.(int))
}

func (h *IntHeap) Pop() interface{} {
	old := *h
	n := len(old)
	x := old[n-1]
	*h = old[:n-1]
	return x
}

func main() {
	dq := list.New()
	dq.PushBack(20)
	dq.PushFront(10)
	dq.PushBack(40)
	fmt.Print("deque:")
	for e := dq.Front(); e != nil; e = e.Next() {
		fmt.Print(" ", e.Value)
	}
	fmt.Println()
	fmt.Println("pollFirst:", dq.Remove(dq.Front()))
	fmt.Println("pollLast:", dq.Remove(dq.Back()))
	fmt.Println("left:", dq.Front().Value)

	pq := &IntHeap{}
	heap.Push(pq, 30)
	heap.Push(pq, 10)
	heap.Push(pq, 50)
	fmt.Print("priority order:")
	for pq.Len() > 0 {
		fmt.Print(" ", heap.Pop(pq))
	}
	fmt.Println()
}

```

> **Note:** A hospital emergency room works like a priority queue. A patient in danger is seen before someone with a small cut, even if the second one arrived first.

## 11. Time and Space Complexity

Every queue operation touches only one end. So each one takes constant time.

| Operation or Approach | Time | Space | Why |
|---|---|---|---|
| Enqueue (circular array) | O(1) | O(1) | One index update and one write |
| Dequeue (circular array) | O(1) | O(1) | One read and one index update |
| Peek and isEmpty | O(1) | O(1) | Read `arr[front]` or `size` |
| Enqueue or dequeue (linked list) | O(1) | O(1) per node | Only head or tail changes |
| Dequeue by removing index 0 | O(n) | O(1) | Every other item shifts left |
| Priority queue insert or remove | O(log n) | O(1) | The heap fixes one path |

Storing n items takes O(n) space. The circular array always holds `capacity` slots, even when fewer items are stored. The linked list uses exactly n nodes, but each node also stores a pointer.

A linked list enqueue also creates a new node each time. That is still O(1). In practice it is slower than writing into an array slot.

## 12. Common Mistakes

These are the bugs beginners hit most often with queues.

- **Removing from the front of a plain list.** `list.pop(0)` in Python or `remove(0)` on a Java ArrayList shifts every item. Each dequeue becomes O(n). Fix: use `collections.deque` or `ArrayDeque`.
- **Forgetting the wrap.** Writing `rear = rear + 1` runs past the end of the array. Fix: always write `(rear + 1) % capacity` for both indices.
- **Telling full from empty with the indices only.** In a circle both cases can look the same. Fix: keep a `size` count, or always leave one slot empty.
- **Not resetting tail.** When the last node leaves a linked list queue, `head` becomes null but `tail` still points at the old node. Fix: set `tail` to null too.
- **Expecting pop to return a value in C++.** `queue::pop()` returns nothing. Fix: read `front()` first and then call `pop()`.
- **Dequeue on an empty queue.** This underflow crashes the program or returns rubbish. Fix: check isEmpty before every dequeue or peek.

## 13. When To Use It

Look for these signals in the problem statement.

- Items must be handled **in the order they arrive**, such as requests, tasks or messages.
- The problem says **level by level**, nearest first or fewest steps. That is breadth first search (BFS), and BFS runs on a queue.
- Something is **produced in one place and used in another** at a different speed. A queue sits between them as a buffer.
- Only the **recent items** matter, such as the last 3000 milliseconds. Old items drop off the front while new ones join the back.
- You only ever need the **oldest** item and never one from the middle.

![Decision chart: serve in arrival order means a queue. Both ends means a deque. Smallest or largest first means a priority queue](images/queue-introduction/15-when-to-use-6b323cf6.png)

*Pick the queue type from what the problem needs.*

### Classic Problems

- Implement Queue using Stacks, LeetCode 232
- Design Circular Queue, LeetCode 622 (the array queue from this doc)
- Number of Recent Calls, LeetCode 933 (old calls drop off the front)
- Binary Tree Level Order Traversal, LeetCode 102 (BFS with a queue)
- Rotting Oranges, LeetCode 994 (BFS on a grid)

## 14. Key Takeaways

- A queue is First In First Out. Items join at the back and leave from the front.
- The four operations are enqueue, dequeue, peek and isEmpty. Each one runs in O(1).
- Never dequeue by shifting a plain array. Move a `front` index instead.
- A circular array wraps both indices with `(i + 1) % capacity` and keeps a `size` count to tell full from empty.
- A linked list queue keeps `head` and `tail`. It never fills up but stores an extra pointer per item.
- In real code use the built in queue: `std::queue`, `ArrayDeque`, `collections.deque`, `Queue` in C# or a slice in Go.
- A deque opens both ends. A priority queue drops FIFO and serves the smallest or largest item first in O(log n).
