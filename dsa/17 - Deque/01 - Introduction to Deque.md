# Introduction to Deque

> A gentle introduction to the deque, the double ended queue you can push and pop from both sides.

Source: https://algorithmxlr8.io/dsa-topic/deque-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/deque-introduction-4756cb2e6cdddcf90afb.mp4)

[![Video lesson](images/deque-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/deque-introduction-4756cb2e6cdddcf90afb.mp4)

## Introduction

A **deque** (pronounced "deck") is a row of items where you can add or remove at both ends. The name is short for **double ended queue**.

Think of the line at a railway ticket counter. Usually people join at the back and leave from the front. Now picture a counter where someone may also slip in at the front or walk away from the back. That line is a deque.

A stack works at one end only. A queue adds at one end and removes at the other. A deque opens both ends for both jobs, and each of those moves is still **O(1)**. Deques power the sliding window maximum problem and 0-1 BFS. They also come up often in design questions in interviews.

By the end of this doc you will be able to use a deque in all five languages and build one yourself with a circular array.

![A deque holding 5, 10, 20 with front pointing at 5 and back pointing at 20](images/deque-introduction/01-overview-96554034.png)

*Items can be added or removed at the front and at the back in O(1).*

## 1. The Problem It Solves

You keep a row of numbers 10, 20. Now you want to put 5 in front of them. Later you may need to take an item from the front or from the back.

### The Naive Way

The first idea is a plain array or list. Adding at the back is easy. You write the value into the next free cell.

Adding at the front is the problem. Index 0 already holds 10. So every item must move one cell to the right to make room. Only then can 5 go into index 0.

![Array after inserting 5 at index 0. The values 10 and 20 had to shift right to indices 1 and 2](images/deque-introduction/02-naive-shift-2264de5f.png)

*To add 5 at the front of a plain array, 10 and 20 must both shift right.*

| Operation | Plain array | Moves for n items |
|---|---|---|
| Add at back | O(1) | 0 |
| Remove from back | O(1) | 0 |
| Add at front | O(n) | n |
| Remove from front | O(n) | n − 1 |

### Why the Naive Way Is Slow

Here we moved only 2 items. With 1,00,000 items a single front insert moves 1,00,000 items.

Doing n front inserts one after another costs about n²/2 moves in total. That is **O(n²)**. For n = 1,00,000 it is about 5 billion moves.

Python lists behave the same way. `list.insert(0, x)` and `list.pop(0)` both shift every other item. So each one costs O(n).

## 2. The Core Idea

Do not move the items. Move the ends.

Keep the items in an array as before. Also keep two numbers. `head` is the index where the front item sits. `count` is how many items the deque holds.

To add at the front we step `head` one cell to the left and write the new value there. Nothing else moves.

But what if `head` is already 0? There is no cell at index −1. So we **wrap around** to the last cell of the array. An array used this way is called a **circular array** or **ring buffer**. Its last cell is treated as the neighbour of its first cell.

![head is 0 with front 10. Push front 5 moves head to 3 so the front is 5. Pop front moves head back to 0 with front 10](images/deque-introduction/03-core-idea-7c014dbd.png)

*Push front moves head from 0 to 3 by wrapping. Pop front moves it back.*

> 💡 **Never shift the items. Change `head` and `count` instead, and wrap around the array with %.**

Why is this always correct? The deque is read starting at `head` and walking right with wrap around, for `count` items. Moving `head` one cell left puts exactly one new cell in front of that order. Every old item keeps its cell, so the old order stays the same behind it.

Each push or pop now changes one cell and one or two numbers. That is O(1) work no matter how many items the deque holds.

## 3. The Four Operations

Every deque gives you four main operations. Two add an item and two remove one.

- **push front**: adds an item before the current first item.
- **push back**: adds an item after the current last item.
- **pop front**: removes the first item and returns it.
- **pop back**: removes the last item and returns it.

Two helper operations only look. **peek front** returns the first item without removing it. **peek back** does the same for the last item. Every deque can also tell you its size and whether it is empty.

![Push front 5 and push back 20 feed the deque 5, 10, 20. Pop front gives 5 and pop back gives 20](images/deque-introduction/04-four-ops-18025ef3.png)

*Two operations add at the ends and two remove from the ends.*

### A Tiny Example

Start with an empty deque and apply these moves in order.

| Operation | Returns | Deque after |
|---|---|---|
| push back 10 | nothing | 10 |
| push back 20 | nothing | 10, 20 |
| push front 5 | nothing | 5, 10, 20 |
| pop back | 20 | 5, 10 |
| pop front | 5 | 10 |

The front and the back are independent. Working on one end never disturbs the other end.

### Names in Each Language

| Operation | C++ | Java | Python | C# | Go |
|---|---|---|---|---|---|
| push front | push_front | addFirst | appendleft | AddFirst | PushFront |
| push back | push_back | addLast | append | AddLast | PushBack |
| pop front | pop_front | pollFirst | popleft | RemoveFirst | Remove(Front()) |
| pop back | pop_back | pollLast | pop | RemoveLast | Remove(Back()) |
| peek front | front | peekFirst | dq[0] | First.Value | Front().Value |
| peek back | back | peekLast | dq[-1] | Last.Value | Back().Value |

> **Note:** In C++ `pop_front()` and `pop_back()` return nothing. Read the value with `front()` or `back()` first and then pop it.

## 4. Deque vs Stack vs Queue

A **stack** adds and removes at the same end. The last item in is the first out. A **queue** adds at the back and removes from the front. The first item in is the first out.

A deque allows both of these patterns. So one deque can act as a stack or as a queue.

![A deque with both ends open can act as a stack using one end only or as a queue adding at the back and removing at the front](images/deque-introduction/05-compare-2a88a2f8.png)

*Limit a deque to one end and it is a stack. Add at the back and remove at the front and it is a queue.*

| Structure | Add at | Remove from | Order |
|---|---|---|---|
| **Stack** | One end | Same end | Last in first out |
| **Queue** | Back | Front | First in first out |
| **Deque** | Front or back | Front or back | You choose |

> 💡 A deque can do everything a stack or a queue can do. Use push back with pop back for a stack. Use push back with pop front for a queue.

So why use a plain stack or queue at all? They make your intent clear and stop you from using the wrong end by mistake.

## 5. How It Works Inside

Our deque keeps three things. `data` is the array. `head` is the index of the front item. `count` is the number of items. The length of `data` is called the **capacity**.

The cells form a ring. After the last index we come back to index 0. The % operator gives the remainder after division, and it does this wrap for us.

![Four cells i=0 to i=3 joined in a line, with an arrow from i=3 back to i=0](images/deque-introduction/06-ring-0170f510.png)

*With capacity 4 the cell after index 3 is index 0.*

### Index Rules

Every operation uses one of these formulas. The examples use capacity 4 and the states from the dry run in the next section.

| Need | Formula | Example |
|---|---|---|
| Front item | head | head = 3 |
| Next free cell at the back | (head + count) % capacity | (0 + 2) % 4 = 2 |
| Last item | (head + count − 1) % capacity | (3 + 3 − 1) % 4 = 1 |
| New head after push front | (head − 1 + capacity) % capacity | (0 − 1 + 4) % 4 = 3 |
| New head after pop front | (head + 1) % capacity | (3 + 1) % 4 = 0 |

The + capacity in the push front rule matters. In C++, Java, C# and Go the expression −1 % 4 gives −1. Python gives 3. Adding the capacity first keeps the number positive in every language.

### Growing When Full

When `count` equals the capacity there is no free cell. We make a new array of twice the size. Then we copy the items in deque order. The front item goes to index 0, the next one to index 1 and so on. Finally we set `head = 0`.

Copying costs O(n), but it happens rarely. The capacity doubles each time, so n pushes copy fewer than 2n items in total. Spread over all pushes that is O(1) per push. This kind of average is called **amortised O(1)**.

> **Note:** Do not copy the old cells into the same indices of the new array. If the items wrap around, that breaks their order. Always copy starting from `head`.

## 6. Step by Step Example

We run the tiny example from section 3 on our circular array. The capacity is 4. At the start `head = 0` and `count = 0`.

### Push Back 10 and 20

`pushBack(10)` writes at (0 + 0) % 4 = 0 and `count` becomes 1. `pushBack(20)` writes at (0 + 1) % 4 = 1 and `count` becomes 2.

![Cells i=0 holds 10 marked front and i=1 holds 20 marked back. Cells 2 and 3 are free. head is 0 and count is 2](images/deque-introduction/07-push-back-5a50f2ed.png)

*After two push backs the deque is 10, 20 with head 0.*

### Push Front 5

`head` is 0, so it wraps. The new head is (0 − 1 + 4) % 4 = 3. We write 5 at index 3 and `count` becomes 3.

In the array the 5 sits after 20. In deque order it comes first, because reading starts at `head`.

![Cell i=3 holds 5 marked front, i=0 holds 10, i=1 holds 20 marked back and i=2 is free. head is 3](images/deque-introduction/08-push-front-e2a09b73.png)

*Push front wraps head to 3. The deque is 5, 10, 20.*

### Pop Back

The last item is at (3 + 3 − 1) % 4 = 1. That cell holds 20, so `popBack()` returns 20 and `count` becomes 2.

We do not clear the cell. It is outside the deque now and a later write will overwrite it.

![Cell i=1 holding 20 is removed. i=3 holds 5 marked front and i=0 holds 10 marked back](images/deque-introduction/09-pop-back-5539b4f8.png)

*Pop back returns 20. The back is now index 0.*

### Pop Front

The front item is at `head = 3`. It holds 5, so `popFront()` returns 5. The new head is (3 + 1) % 4 = 0 and `count` becomes 1.

The deque now holds only 10. That one item is both the front and the back.

![Cell i=3 holding 5 is removed. Only i=0 with 10 remains and it is both front and back. head is 0 and count is 1](images/deque-introduction/10-pop-front-cbaec5a7.png)

*Pop front returns 5 and head wraps back to 0.*

| Step | Operation | head | count | Returns | Deque |
|---|---|---|---|---|---|
| 0 | start | 0 | 0 | none | empty |
| 1 | pushBack(10) | 0 | 1 | none | 10 |
| 2 | pushBack(20) | 0 | 2 | none | 10, 20 |
| 3 | pushFront(5) | 3 | 3 | none | 5, 10, 20 |
| 4 | popBack() | 3 | 2 | 20 | 5, 10 |
| 5 | popFront() | 0 | 1 | 5 | 10 |

### Fill Up and Grow

Now push back 20 and 30 and then push front 5 again. The writes go to index 1 and index 2. Then `head` wraps from 0 to 3 and 5 goes to index 3.

The deque is 5, 10, 20, 30 with `head = 3` and `count = 4`. All 4 cells are in use.

![Cells hold 10, 20, 30, 5 at indices 0 to 3. Front is index 3 and back is index 2. head is 3, count is 4 and capacity 4 is full](images/deque-introduction/11-full-5859fd4b.png)

*Capacity 4 is full. The deque order is 5, 10, 20, 30.*

Next `pushBack(40)` finds the array full. It grows to capacity 8 and copies 5, 10, 20, 30 into indices 0 to 3 in deque order. `head` becomes 0. Then 40 goes to (0 + 4) % 8 = 4.

![New array of capacity 8 holds 5, 10, 20, 30, 40 at indices 0 to 4 with indices 5 to 7 free. head is 0 and count is 5](images/deque-introduction/12-grown-df52e623.png)

*After growing the items sit in order from index 0 and 40 goes to index 4.*

Popping everything from the front now gives 5 10 20 30 40. The order survived both the wrap and the growth.

## 7. Code Implementation

The `Deque` class below is the circular array from section 5. It has `pushFront`, `pushBack`, `popFront`, `popBack`, `peekFront` and `peekBack`. It also has `size`, `isEmpty` and `capacity`. The `main` function runs the dry run above and prints each result.

C# uses PascalCase names such as `PushFront`. Python uses snake_case names such as `push_front`. Popping or peeking an empty deque raises an error in every language.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <stdexcept>
using namespace std;

class Deque {
    vector<int> data;
    int head = 0;
    int count = 0;

    void grow() {
        int capacity = data.size();
        vector<int> bigger(capacity * 2);
        for (int i = 0; i < count; i++) {
            bigger[i] = data[(head + i) % capacity];
        }
        data = bigger;
        head = 0;
    }

public:
    Deque(int capacity) : data(capacity) {}

    void pushFront(int x) {
        if (count == (int)data.size()) grow();
        int capacity = data.size();
        head = (head - 1 + capacity) % capacity;
        data[head] = x;
        count++;
    }

    void pushBack(int x) {
        if (count == (int)data.size()) grow();
        int capacity = data.size();
        data[(head + count) % capacity] = x;
        count++;
    }

    int popFront() {
        if (count == 0) throw runtime_error("deque is empty");
        int capacity = data.size();
        int x = data[head];
        head = (head + 1) % capacity;
        count--;
        return x;
    }

    int popBack() {
        if (count == 0) throw runtime_error("deque is empty");
        int capacity = data.size();
        int x = data[(head + count - 1) % capacity];
        count--;
        return x;
    }

    int peekFront() {
        if (count == 0) throw runtime_error("deque is empty");
        return data[head];
    }

    int peekBack() {
        if (count == 0) throw runtime_error("deque is empty");
        int capacity = data.size();
        return data[(head + count - 1) % capacity];
    }

    int size() { return count; }
    bool isEmpty() { return count == 0; }
    int capacity() { return data.size(); }
};

int main() {
    Deque dq(4);
    dq.pushBack(10);
    dq.pushBack(20);
    dq.pushFront(5);
    cout << "front = " << dq.peekFront() << ", back = " << dq.peekBack() << ", size = " << dq.size() << endl;
    cout << "popBack = " << dq.popBack() << endl;
    cout << "popFront = " << dq.popFront() << endl;
    cout << "front = " << dq.peekFront() << ", back = " << dq.peekBack() << ", size = " << dq.size() << endl;

    dq.pushBack(20);
    dq.pushBack(30);
    dq.pushFront(5);
    cout << "size = " << dq.size() << ", capacity = " << dq.capacity() << endl;
    dq.pushBack(40);
    cout << "size = " << dq.size() << ", capacity = " << dq.capacity() << endl;
    cout << dq.popFront();
    while (!dq.isEmpty()) {
        cout << " " << dq.popFront();
    }
    cout << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static class Deque {
        private int[] data;
        private int head = 0;
        private int count = 0;

        Deque(int capacity) {
            data = new int[capacity];
        }

        private void grow() {
            int capacity = data.length;
            int[] bigger = new int[capacity * 2];
            for (int i = 0; i < count; i++) {
                bigger[i] = data[(head + i) % capacity];
            }
            data = bigger;
            head = 0;
        }

        void pushFront(int x) {
            if (count == data.length) grow();
            int capacity = data.length;
            head = (head - 1 + capacity) % capacity;
            data[head] = x;
            count++;
        }

        void pushBack(int x) {
            if (count == data.length) grow();
            int capacity = data.length;
            data[(head + count) % capacity] = x;
            count++;
        }

        int popFront() {
            if (count == 0) throw new RuntimeException("deque is empty");
            int capacity = data.length;
            int x = data[head];
            head = (head + 1) % capacity;
            count--;
            return x;
        }

        int popBack() {
            if (count == 0) throw new RuntimeException("deque is empty");
            int capacity = data.length;
            int x = data[(head + count - 1) % capacity];
            count--;
            return x;
        }

        int peekFront() {
            if (count == 0) throw new RuntimeException("deque is empty");
            return data[head];
        }

        int peekBack() {
            if (count == 0) throw new RuntimeException("deque is empty");
            int capacity = data.length;
            return data[(head + count - 1) % capacity];
        }

        int size() { return count; }
        boolean isEmpty() { return count == 0; }
        int capacity() { return data.length; }
    }

    public static void main(String[] args) {
        Deque dq = new Deque(4);
        dq.pushBack(10);
        dq.pushBack(20);
        dq.pushFront(5);
        System.out.println("front = " + dq.peekFront() + ", back = " + dq.peekBack() + ", size = " + dq.size());
        System.out.println("popBack = " + dq.popBack());
        System.out.println("popFront = " + dq.popFront());
        System.out.println("front = " + dq.peekFront() + ", back = " + dq.peekBack() + ", size = " + dq.size());

        dq.pushBack(20);
        dq.pushBack(30);
        dq.pushFront(5);
        System.out.println("size = " + dq.size() + ", capacity = " + dq.capacity());
        dq.pushBack(40);
        System.out.println("size = " + dq.size() + ", capacity = " + dq.capacity());
        System.out.print(dq.popFront());
        while (!dq.isEmpty()) {
            System.out.print(" " + dq.popFront());
        }
        System.out.println();
    }
}
```

**python**

```python
class Deque:
    def __init__(self, capacity):
        self.data = [0] * capacity
        self.head = 0
        self.count = 0

    def grow(self):
        capacity = len(self.data)
        bigger = [0] * (capacity * 2)
        for i in range(self.count):
            bigger[i] = self.data[(self.head + i) % capacity]
        self.data = bigger
        self.head = 0

    def push_front(self, x):
        if self.count == len(self.data):
            self.grow()
        capacity = len(self.data)
        self.head = (self.head - 1 + capacity) % capacity
        self.data[self.head] = x
        self.count += 1

    def push_back(self, x):
        if self.count == len(self.data):
            self.grow()
        capacity = len(self.data)
        self.data[(self.head + self.count) % capacity] = x
        self.count += 1

    def pop_front(self):
        if self.count == 0:
            raise IndexError("deque is empty")
        capacity = len(self.data)
        x = self.data[self.head]
        self.head = (self.head + 1) % capacity
        self.count -= 1
        return x

    def pop_back(self):
        if self.count == 0:
            raise IndexError("deque is empty")
        capacity = len(self.data)
        x = self.data[(self.head + self.count - 1) % capacity]
        self.count -= 1
        return x

    def peek_front(self):
        if self.count == 0:
            raise IndexError("deque is empty")
        return self.data[self.head]

    def peek_back(self):
        if self.count == 0:
            raise IndexError("deque is empty")
        capacity = len(self.data)
        return self.data[(self.head + self.count - 1) % capacity]

    def size(self):
        return self.count

    def is_empty(self):
        return self.count == 0

    def capacity(self):
        return len(self.data)


if __name__ == "__main__":
    dq = Deque(4)
    dq.push_back(10)
    dq.push_back(20)
    dq.push_front(5)
    print(f"front = {dq.peek_front()}, back = {dq.peek_back()}, size = {dq.size()}")
    print(f"popBack = {dq.pop_back()}")
    print(f"popFront = {dq.pop_front()}")
    print(f"front = {dq.peek_front()}, back = {dq.peek_back()}, size = {dq.size()}")

    dq.push_back(20)
    dq.push_back(30)
    dq.push_front(5)
    print(f"size = {dq.size()}, capacity = {dq.capacity()}")
    dq.push_back(40)
    print(f"size = {dq.size()}, capacity = {dq.capacity()}")
    print(dq.pop_front(), end="")
    while not dq.is_empty():
        print(" " + str(dq.pop_front()), end="")
    print()
```

**csharp**

```csharp
using System;

class Deque
{
    private int[] data;
    private int head = 0;
    private int count = 0;

    public Deque(int capacity)
    {
        data = new int[capacity];
    }

    private void Grow()
    {
        int capacity = data.Length;
        int[] bigger = new int[capacity * 2];
        for (int i = 0; i < count; i++)
        {
            bigger[i] = data[(head + i) % capacity];
        }
        data = bigger;
        head = 0;
    }

    public void PushFront(int x)
    {
        if (count == data.Length) Grow();
        int capacity = data.Length;
        head = (head - 1 + capacity) % capacity;
        data[head] = x;
        count++;
    }

    public void PushBack(int x)
    {
        if (count == data.Length) Grow();
        int capacity = data.Length;
        data[(head + count) % capacity] = x;
        count++;
    }

    public int PopFront()
    {
        if (count == 0) throw new InvalidOperationException("deque is empty");
        int capacity = data.Length;
        int x = data[head];
        head = (head + 1) % capacity;
        count--;
        return x;
    }

    public int PopBack()
    {
        if (count == 0) throw new InvalidOperationException("deque is empty");
        int capacity = data.Length;
        int x = data[(head + count - 1) % capacity];
        count--;
        return x;
    }

    public int PeekFront()
    {
        if (count == 0) throw new InvalidOperationException("deque is empty");
        return data[head];
    }

    public int PeekBack()
    {
        if (count == 0) throw new InvalidOperationException("deque is empty");
        int capacity = data.Length;
        return data[(head + count - 1) % capacity];
    }

    public int Size() { return count; }
    public bool IsEmpty() { return count == 0; }
    public int Capacity() { return data.Length; }
}

class Program
{
    static void Main()
    {
        Deque dq = new Deque(4);
        dq.PushBack(10);
        dq.PushBack(20);
        dq.PushFront(5);
        Console.WriteLine("front = " + dq.PeekFront() + ", back = " + dq.PeekBack() + ", size = " + dq.Size());
        Console.WriteLine("popBack = " + dq.PopBack());
        Console.WriteLine("popFront = " + dq.PopFront());
        Console.WriteLine("front = " + dq.PeekFront() + ", back = " + dq.PeekBack() + ", size = " + dq.Size());

        dq.PushBack(20);
        dq.PushBack(30);
        dq.PushFront(5);
        Console.WriteLine("size = " + dq.Size() + ", capacity = " + dq.Capacity());
        dq.PushBack(40);
        Console.WriteLine("size = " + dq.Size() + ", capacity = " + dq.Capacity());
        Console.Write(dq.PopFront());
        while (!dq.IsEmpty())
        {
            Console.Write(" " + dq.PopFront());
        }
        Console.WriteLine();
    }
}
```

**go**

```go
package main

import "fmt"

type Deque struct {
	data  []int
	head  int
	count int
}

func newDeque(capacity int) *Deque {
	return &Deque{data: make([]int, capacity)}
}

func (d *Deque) grow() {
	capacity := len(d.data)
	bigger := make([]int, capacity*2)
	for i := 0; i < d.count; i++ {
		bigger[i] = d.data[(d.head+i)%capacity]
	}
	d.data = bigger
	d.head = 0
}

func (d *Deque) pushFront(x int) {
	if d.count == len(d.data) {
		d.grow()
	}
	capacity := len(d.data)
	d.head = (d.head - 1 + capacity) % capacity
	d.data[d.head] = x
	d.count++
}

func (d *Deque) pushBack(x int) {
	if d.count == len(d.data) {
		d.grow()
	}
	capacity := len(d.data)
	d.data[(d.head+d.count)%capacity] = x
	d.count++
}

func (d *Deque) popFront() int {
	if d.count == 0 {
		panic("deque is empty")
	}
	capacity := len(d.data)
	x := d.data[d.head]
	d.head = (d.head + 1) % capacity
	d.count--
	return x
}

func (d *Deque) popBack() int {
	if d.count == 0 {
		panic("deque is empty")
	}
	capacity := len(d.data)
	x := d.data[(d.head+d.count-1)%capacity]
	d.count--
	return x
}

func (d *Deque) peekFront() int {
	if d.count == 0 {
		panic("deque is empty")
	}
	return d.data[d.head]
}

func (d *Deque) peekBack() int {
	if d.count == 0 {
		panic("deque is empty")
	}
	capacity := len(d.data)
	return d.data[(d.head+d.count-1)%capacity]
}

func (d *Deque) size() int {
	return d.count
}

func (d *Deque) isEmpty() bool {
	return d.count == 0
}

func (d *Deque) capacity() int {
	return len(d.data)
}

func main() {
	dq := newDeque(4)
	dq.pushBack(10)
	dq.pushBack(20)
	dq.pushFront(5)
	fmt.Printf("front = %d, back = %d, size = %d\n", dq.peekFront(), dq.peekBack(), dq.size())
	fmt.Printf("popBack = %d\n", dq.popBack())
	fmt.Printf("popFront = %d\n", dq.popFront())
	fmt.Printf("front = %d, back = %d, size = %d\n", dq.peekFront(), dq.peekBack(), dq.size())

	dq.pushBack(20)
	dq.pushBack(30)
	dq.pushFront(5)
	fmt.Printf("size = %d, capacity = %d\n", dq.size(), dq.capacity())
	dq.pushBack(40)
	fmt.Printf("size = %d, capacity = %d\n", dq.size(), dq.capacity())
	fmt.Print(dq.popFront())
	for !dq.isEmpty() {
		fmt.Print(" ", dq.popFront())
	}
	fmt.Println()
}
```

- `head` is the index of the front item and `count` is the number of items. The capacity is just the array length, so it needs no extra variable.
- `pushFront` first moves `head` one step left with `(head − 1 + capacity) % capacity`. Then it writes the value at the new `head`.
- `pushBack` writes at `(head + count) % capacity`. That is the first free cell after the last item. `head` does not change.
- `popFront` reads `data[head]` and moves `head` one step right. `popBack` reads the cell at `(head + count − 1) % capacity` and only lowers `count`.
- Both push methods call `grow` when `count` equals the capacity. `grow` copies item i from `(head + i) % capacity` to index i and sets `head` to 0.
- The first four lines printed are `front = 5, back = 20, size = 3`, `popBack = 20`, `popFront = 5` and `front = 10, back = 10, size = 1`. Then come `size = 4, capacity = 4`, `size = 5, capacity = 8` and `5 10 20 30 40`. These match the dry run.

## 8. Using the Built In Deque

In an interview you rarely build a deque yourself. C++, Java and Python ship one in the standard library. It is fast and well tested.

C# and Go have no deque type in their standard libraries. The usual choice there is a **doubly linked list**. That is a chain of nodes where each node links to the one before it and the one after it, so adding or removing at either end is O(1).

The program below runs the tiny example from section 3 with each language's own tools. It prints `front = 5, back = 20, size = 3`, then `popBack = 20` and `popFront = 5`. The last line is `front = 10, back = 10, size = 1`.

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
    cout << "front = " << dq.front() << ", back = " << dq.back() << ", size = " << dq.size() << endl;

    int last = dq.back();
    dq.pop_back();
    cout << "popBack = " << last << endl;

    int first = dq.front();
    dq.pop_front();
    cout << "popFront = " << first << endl;

    cout << "front = " << dq.front() << ", back = " << dq.back() << ", size = " << dq.size() << endl;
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
        System.out.println("front = " + dq.peekFirst() + ", back = " + dq.peekLast() + ", size = " + dq.size());

        int last = dq.pollLast();
        System.out.println("popBack = " + last);

        int first = dq.pollFirst();
        System.out.println("popFront = " + first);

        System.out.println("front = " + dq.peekFirst() + ", back = " + dq.peekLast() + ", size = " + dq.size());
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
    print(f"front = {dq[0]}, back = {dq[-1]}, size = {len(dq)}")

    last = dq.pop()
    print(f"popBack = {last}")

    first = dq.popleft()
    print(f"popFront = {first}")

    print(f"front = {dq[0]}, back = {dq[-1]}, size = {len(dq)}")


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
        Console.WriteLine("front = " + dq.First.Value + ", back = " + dq.Last.Value + ", size = " + dq.Count);

        int last = dq.Last.Value;
        dq.RemoveLast();
        Console.WriteLine("popBack = " + last);

        int first = dq.First.Value;
        dq.RemoveFirst();
        Console.WriteLine("popFront = " + first);

        Console.WriteLine("front = " + dq.First.Value + ", back = " + dq.Last.Value + ", size = " + dq.Count);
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
	fmt.Printf("front = %d, back = %d, size = %d\n", dq.Front().Value, dq.Back().Value, dq.Len())

	last := dq.Remove(dq.Back()).(int)
	fmt.Printf("popBack = %d\n", last)

	first := dq.Remove(dq.Front()).(int)
	fmt.Printf("popFront = %d\n", first)

	fmt.Printf("front = %d, back = %d, size = %d\n", dq.Front().Value, dq.Back().Value, dq.Len())
}
```

- **C++**: `std::deque` also allows `dq[i]` in O(1). Its `pop_front` and `pop_back` return nothing. So read the value first.
- **Java**: use `ArrayDeque`. It is a circular array like ours and is faster than `LinkedList`. It does not accept null. Avoid the old `Stack` class.
- **Python**: use `collections.deque`. Both ends are O(1). Reading an item near the middle with `dq[i]` is O(n).
- **C#**: `LinkedList` has `AddFirst`, `AddLast`, `RemoveFirst` and `RemoveLast`. Read `First.Value` or `Last.Value` before you remove.
- **Go**: `list.New()` from `container/list` gives a doubly linked list. `Remove` returns the value as `any`. Convert it with `.(int)`.

> 💡 Use the built in deque in interviews. Build your own only when the question asks you to design one.

## 9. Time and Space Complexity

Every end operation touches one cell and one or two counters. Only the middle of the deque is slow.

| Operation | Time | Space | Why |
|---|---|---|---|
| push front or back | O(1) amortised | O(1) | One write. A rare grow copies n items |
| pop front or back | O(1) | O(1) | One read and a counter change |
| peek front or back | O(1) | O(1) | One read |
| size and is empty | O(1) | O(1) | count is stored |
| read item i | O(1) | O(1) | Cell (head + i) % capacity |
| insert or delete in the middle | O(n) | O(1) | Items on one side must shift |
| search for a value | O(n) | O(1) | May check every item |

The grow step costs O(n) once in a while. The capacity doubles each time, so the total copy work for n pushes stays below 2n. That makes each push O(1) on average.

Reading item i is O(1) in a circular array and in `std::deque`. In Python `collections.deque` and in a linked list it is O(n).

Space is O(n) for n items. After a grow about half the cells are empty. Pops never shrink the array. A linked list deque uses extra memory for two links per node.

## 10. Common Mistakes

These are the bugs beginners hit most often with deques.

- **Using a plain list for the front.** In Python `list.insert(0, x)` and `list.pop(0)` shift every item. So each is O(n). Fix: use `collections.deque` with `appendleft` and `popleft`.
- **Popping or peeking an empty deque.** In C++ `front()` or `pop_back()` on an empty deque is undefined behaviour. Python raises `IndexError`. Java `pollFirst()` returns null, which crashes when stored in an int. Fix: check that the deque is not empty first.
- **A negative index after the wrap.** Writing `(head − 1) % capacity` gives −1 when head is 0 in C++, Java, C# and Go. Fix: use `(head − 1 + capacity) % capacity`.
- **Off by one at the back.** `(head + count) % capacity` is the next free cell and not the last item. Fix: the last item is at `(head + count − 1) % capacity`.
- **Growing with a plain copy.** Copying cell i of the old array into cell i of the new one breaks the order when the items wrap. Fix: copy item i from `(head + i) % capacity` into index i and set `head` to 0.
- **Mixing up the ends.** Python `pop()` removes from the back. Java `push()` and `pop()` on `ArrayDeque` work on the front. Fix: use names that say the end, such as `popleft` or `pollLast`.

## 11. When To Use It

Look for these signals in the problem statement.

- You must add or remove items at **both ends** of a sequence.
- You keep a window of recent items. New items join at the back and old ones leave from the front. Sometimes items must also leave from the back.
- You need the maximum or minimum of every sliding window. A **monotonic deque** keeps its items in increasing or decreasing order and removes from both ends to keep that order.
- A graph has edge weights of only 0 and 1. In **0-1 BFS** a neighbour reached by a weight 0 edge goes to the front and one reached by a weight 1 edge goes to the back.
- You need a history with a size limit. The newest item goes in at the back and the oldest drops off the front.

![Decision: if you add or remove at both ends use a deque. Otherwise use a stack when adding and removing at the same end and a queue when not](images/deque-introduction/13-when-to-use-ce8b3ff0.png)

*Both ends means a deque. One end means a stack. Opposite ends means a queue.*

### Classic Problems

- Design Circular Deque, LeetCode 641 (the circular array from this doc)
- Sliding Window Maximum, LeetCode 239 (monotonic deque)
- Shortest Subarray with Sum at Least K, LeetCode 862 (deque of prefix sums)
- Jump Game VI, LeetCode 1696 (monotonic deque)
- Minimum Cost to Make at Least One Valid Path in a Grid, LeetCode 1368 (0-1 BFS)

## 12. Key Takeaways

- A deque is a double ended queue. You can add and remove at the front and at the back.
- All four end operations are O(1). On an array based deque the pushes are amortised O(1) because of the rare grow.
- A plain array is slow at the front because every item must shift. A deque moves `head` instead of moving the items.
- A circular array keeps `head` and `count` and wraps with %. Push front uses `(head − 1 + capacity) % capacity`.
- A deque can act as a stack or as a queue. It is also the base of the monotonic deque and 0-1 BFS.
- In code use `std::deque`, `ArrayDeque` or `collections.deque`. In C# use `LinkedList` and in Go use `container/list`.
