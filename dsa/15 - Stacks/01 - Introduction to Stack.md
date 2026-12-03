# Introduction to Stack

> Understand stack behavior using Last In First Out (LIFO) principle

Source: https://algorithmxlr8.io/dsa-topic/stack-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/stack-introduction-87b358ce59b278b3bfbd.mp4)

[![Video lesson](images/stack-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/stack-introduction-87b358ce59b278b3bfbd.mp4)

## Introduction

A **stack** is a linear data structure where you add and remove items at one end only. That end is called the **top**.

Think about a pile of plates in a canteen. You always place a new plate on top. You always pick a plate from the top. Nobody pulls a plate from the middle or the bottom.

This gives a stack its one rule called **LIFO**. It stands for Last In First Out. The item added last is the first one to come out. Undo in an editor, the back button in a browser and function calls in every program all work this way. Stack questions such as matching brackets and next greater element are very common in interviews.

By the end of this doc you will be able to build a stack with an array or a linked list and use the built-in stack of your language.

![A vertical stack with 30 on top, 20 in the middle and 10 at the bottom. Push and pop both happen at the top](images/stack-introduction/01-overview-b531499d.png)

*Every push and every pop happens at the top. The bottom never moves.*

## 1. The Problem It Solves

Many tasks need the **newest item first**. An editor must undo your last action first. A browser must go back to the page you saw just before this one.

Here is the example we will use through the whole doc. We add the values 10, 20 and 30 one by one. Then we take them out one by one. We must always get the newest value first, so the answer order is 30, 20, 10.

### The Naive Way

A first idea is to keep the newest value at index 0 of an array. Then the newest value is always easy to find. But every new value must push the old ones one step to the right to make room.

![Array 30, 20, 10, empty, empty. The new 30 sits at index 0 and 20 and 10 were shifted right](images/stack-introduction/02-naive-shift-98052d5d.png)

*Putting 30 at the front forces 20 and 10 to move first.*

| Operation | Array after | Values moved |
|---|---|---|
| add 10 | 10 | 0 |
| add 20 | 20, 10 | 1 |
| add 30 | 30, 20, 10 | 2 |
| remove 30 | 20, 10 | 2 |

### Why the Naive Way Is Slow

With n values already inside, adding one more moves n values. Removing from the front moves n − 1 values back. So each add or remove costs **O(n)**, and n adds cost about n²/2 moves in total.

For n = 100,000 that is about 5 billion moves. We only ever need the newest value, so moving all the old ones is wasted work.

## 2. The Core Idea

Flip the array around. Keep the oldest value at index 0 and put each new value at the **end**. Then the newest value sits right after the last one and nothing has to move.

We keep one number called `top`. It is the index of the newest value. Adding writes at `top + 1`. Removing reads at `top` and then moves `top` back by one.

![Array 10, 20, 30, empty, empty with top = 2 pointing at 30](images/stack-introduction/03-core-idea-3851d26c.png)

*Only the top index changes. The values already inside never shift.*

> 💡 **Work only at the top.** Add on top and remove from the top. The last item in is the first item out.

Why does this always give the newest value first? Each new value goes above every older value. So the value at the top is always the one added most recently. Remove it and the next newest is now on top.

![Values go in as 10, 20, 30 and come out as 30, 20, 10](images/stack-introduction/04-lifo-order-a18fd635.png)

*A stack gives values back in the reverse of the order they went in.*

Each add or remove touches one cell and one counter. So it costs **O(1)** no matter how many values are inside.

## 3. Stack vs Queue

A **queue** is the other simple line of items. It follows **FIFO**, short for First In First Out. Think of people standing in a ticket line. The person who came first is served first.

Feed both the same values 10, 20 and 30. The queue gives back 10 first because it is the oldest. The stack gives back 30 first because it is the newest.

![Same inserts 10, 20, 30. The queue removes 10 first from the front. The stack removes 30 first from the top](images/stack-introduction/05-stack-vs-queue-72baa77f.png)

*A queue serves the oldest item first. A stack serves the newest item first.*

| Feature | Stack | Queue |
|---|---|---|
| Rule | LIFO | FIFO |
| Add at | top | rear |
| Remove from | top | front |
| First out after 10, 20, 30 | 30 | 10 |
| Everyday example | pile of plates | ticket line |

> **Note:** If a problem needs the oldest item first, use a queue. If it needs the newest item first, use a stack.

## 4. Core Operations

A stack has four basic operations. Every one of them works only at the top.

- **push(x)** adds `x` on top. The new value becomes the top.
- **pop()** removes the top value and returns it. The value below it becomes the new top.
- **peek()** returns the top value but does not remove it. Some languages call it `top()`.
- **isEmpty()** returns true when the stack holds no values.

| Operation | Stack before | Result | Stack after |
|---|---|---|---|
| push(40) | 10, 20, 30 | nothing | 10, 20, 30, 40 |
| pop() | 10, 20, 30 | 30 | 10, 20 |
| peek() | 10, 20, 30 | 30 | 10, 20, 30 |
| isEmpty() | 10, 20, 30 | false | 10, 20, 30 |

The stacks in this table are written from bottom to top. So 30 is the top value.

### Overflow and Underflow

Two error cases exist. **Overflow** happens when you push into a stack that is already full. It can only happen when the stack has a fixed capacity.

**Underflow** happens when you pop or peek on an empty stack. There is nothing to return. Every stack must check for this.

> 💡 Check `isEmpty()` before every `pop()` or `peek()`.

## 5. Step by Step Example

Let us trace an array stack with **capacity 5**, which means it has room for 5 values. We push 10, 20 and 30. Then we peek and pop until the stack is empty, and pop once more.

### Start Empty

No value is stored yet, so `top = -1`. The value -1 means there is no valid top index.

![Five empty slots i=0 to i=4 with capacity 5 and top = -1](images/stack-introduction/06-empty-1e3dcd22.png)

*An empty stack starts with top = -1.*

### Push 10

`top` moves from -1 to 0. Then `stack[0] = 10`. Now 10 is the top.

![top = 0 points at 10 in slot i=0. Slots 1 to 4 are empty](images/stack-introduction/07-push-10-5218bb7c.png)

*push(10) moves top to 0 and writes 10 there.*

### Push 20 and 30

push(20) moves `top` to 1 and writes 20. push(30) moves `top` to 2 and writes 30. Now peek() returns **30** and the stack does not change.

![Slots hold 10, 20 and 30 with top = 2 pointing at 30. Slots 3 and 4 are empty](images/stack-introduction/08-push-30-772c9cb1.png)

*After three pushes top = 2 and peek() gives 30.*

### Pop 30

pop() reads `stack[2]`, which is 30. Then `top` moves from 2 to 1. The 30 is still in memory, but it is no longer part of the stack.

![30 at slot 2 is popped and top = 1 now points at 20](images/stack-introduction/09-pop-30-bc4b5f4f.png)

*pop() returns 30 and top moves back to 1.*

### Pop Until Empty

pop() returns 20 and `top` becomes 0. pop() returns 10 and `top` becomes -1. The stack is empty again. One more pop() finds `top == -1` and reports **Underflow**.

![Slots 0 to 2 are popped and top = -1. One more pop() causes Underflow](images/stack-introduction/10-underflow-cb3efeba.png)

*When top is -1 there is nothing to pop.*

| Step | Operation | top before | top after | Returns | Stack (bottom to top) |
|---|---|---|---|---|---|
| 0 | start | none | -1 | none | empty |
| 1 | push(10) | -1 | 0 | none | 10 |
| 2 | push(20) | 0 | 1 | none | 10, 20 |
| 3 | push(30) | 1 | 2 | none | 10, 20, 30 |
| 4 | peek() | 2 | 2 | 30 | 10, 20, 30 |
| 5 | pop() | 2 | 1 | 30 | 10, 20 |
| 6 | pop() | 1 | 0 | 20 | 10 |
| 7 | pop() | 0 | -1 | 10 | empty |
| 8 | pop() | -1 | -1 | Underflow | empty |

The values came out as **30, 20, 10**. That is the reverse of the push order, exactly as LIFO says.

## 6. Array Implementation

An array stack uses three fields. `stack` is the array, `capacity` is its size and `top` is the index of the top value.

- **push**: if `top == capacity − 1` report Overflow. Otherwise do `top++` and then `stack[top] = value`.
- **pop**: if `top == -1` report Underflow. Otherwise save `stack[top]`, do `top--` and return the saved value.
- **peek**: if `top == -1` report it is empty. Otherwise return `stack[top]`.
- **isEmpty**: return `top == -1`.

### When the Array Is Full

The last index of an array of size 5 is 4. So the stack is full when `top` equals `capacity − 1`, which is 4. Pushing 60 now would write past the end of the array.

![Array 10, 20, 30, 40, 50 with top = 4. top equals capacity − 1, so push(60) gives Overflow](images/stack-introduction/11-overflow-d3c15d55.png)

*A full array stack has top = capacity − 1. One more push is an Overflow.*

> **Note:** Dynamic arrays such as C++ `vector` and Python `list` grow by themselves. Stacks built on them do not overflow until memory runs out.

## 7. Linked List Implementation

A **linked list** is a chain of nodes. Each **node** stores a value and a link called `next` to the node after it. The last node links to `null`, which means nothing.

For a stack the head of the list is the top. So `top` points to the newest node, and each node points to the one pushed before it.

![top points to node 30, which links to 20, then 10, then null](images/stack-introduction/12-linked-list-d96d8101.png)

*After pushing 10, 20 and 30 the list reads 30 → 20 → 10 → null.*

### Push on a Linked List

Make a new node with the value. Set its `next` to the current `top`. Then make `top` point to the new node. These are three pointer steps, so push is O(1).

### Pop on a Linked List

If `top` is null report Underflow. Otherwise save `top.data` and move `top` to `top.next`. The old top node is no longer reachable from the stack.

![30 is popped. top now points to 20, which links to 10 and then null](images/stack-introduction/13-linked-pop-60fe8ecd.png)

*pop() moves top from 30 to 20 and returns 30.*

A linked list stack has no fixed capacity, so there is no Overflow check. The cost is one extra pointer stored in every node.

> **Note:** Always push and pop at the head. If you push at the tail of a singly linked list, each pop must walk the whole list to find the node before the tail. That costs O(n).

## 8. Code Implementation

The program below builds both stacks: `StackArray` with a fixed capacity and `StackLinkedList` with nodes. Both have `push`, `pop`, `peek` and `isEmpty`. The `main` function runs the dry run from section 5 on each stack and prints the results.

C# uses PascalCase names such as `Push` and `IsEmpty`. Python uses `is_empty`. To keep the demo short, `pop` and `peek` print a message and return -1 when the stack is empty.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class StackArray {
    vector<int> stack;
    int top;
    int capacity;

public:
    StackArray(int capacity) : stack(capacity), top(-1), capacity(capacity) {}

    void push(int value) {
        if (top == capacity - 1) {
            cout << "Overflow" << endl;
            return;
        }
        top++;
        stack[top] = value;
    }

    int pop() {
        if (top == -1) {
            cout << "Underflow" << endl;
            return -1;
        }
        int value = stack[top];
        top--;
        return value;
    }

    int peek() {
        if (top == -1) {
            cout << "Empty" << endl;
            return -1;
        }
        return stack[top];
    }

    bool isEmpty() {
        return top == -1;
    }
};

class StackLinkedList {
    struct Node {
        int data;
        Node* next;
        Node(int data) : data(data), next(nullptr) {}
    };

    Node* top = nullptr;

public:
    ~StackLinkedList() {
        while (top != nullptr) {
            Node* old = top;
            top = top->next;
            delete old;
        }
    }

    void push(int value) {
        Node* newNode = new Node(value);
        newNode->next = top;
        top = newNode;
    }

    int pop() {
        if (top == nullptr) {
            cout << "Underflow" << endl;
            return -1;
        }
        Node* old = top;
        int value = old->data;
        top = top->next;
        delete old;
        return value;
    }

    int peek() {
        if (top == nullptr) {
            cout << "Empty" << endl;
            return -1;
        }
        return top->data;
    }

    bool isEmpty() {
        return top == nullptr;
    }
};

int main() {
    StackArray arrStack(5);
    arrStack.push(10);
    arrStack.push(20);
    arrStack.push(30);
    cout << "Top: " << arrStack.peek() << endl;
    cout << "Popped: " << arrStack.pop() << endl;
    cout << "Popped: " << arrStack.pop() << endl;
    cout << "Popped: " << arrStack.pop() << endl;
    cout << (arrStack.isEmpty() ? "Empty" : "Not empty") << endl;
    arrStack.pop();

    cout << "----" << endl;

    StackLinkedList listStack;
    listStack.push(10);
    listStack.push(20);
    listStack.push(30);
    cout << "Top: " << listStack.peek() << endl;
    cout << "Popped: " << listStack.pop() << endl;
    cout << "Popped: " << listStack.pop() << endl;
    cout << "Popped: " << listStack.pop() << endl;
    cout << (listStack.isEmpty() ? "Empty" : "Not empty") << endl;
    listStack.pop();
    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        StackArray arrStack = new StackArray(5);
        arrStack.push(10);
        arrStack.push(20);
        arrStack.push(30);
        System.out.println("Top: " + arrStack.peek());
        System.out.println("Popped: " + arrStack.pop());
        System.out.println("Popped: " + arrStack.pop());
        System.out.println("Popped: " + arrStack.pop());
        System.out.println(arrStack.isEmpty() ? "Empty" : "Not empty");
        arrStack.pop();

        System.out.println("----");

        StackLinkedList listStack = new StackLinkedList();
        listStack.push(10);
        listStack.push(20);
        listStack.push(30);
        System.out.println("Top: " + listStack.peek());
        System.out.println("Popped: " + listStack.pop());
        System.out.println("Popped: " + listStack.pop());
        System.out.println("Popped: " + listStack.pop());
        System.out.println(listStack.isEmpty() ? "Empty" : "Not empty");
        listStack.pop();
    }
}

class StackArray {
    int[] stack;
    int top;
    int capacity;

    StackArray(int capacity) {
        this.capacity = capacity;
        stack = new int[capacity];
        top = -1;
    }

    void push(int value) {
        if (top == capacity - 1) {
            System.out.println("Overflow");
            return;
        }
        top++;
        stack[top] = value;
    }

    int pop() {
        if (top == -1) {
            System.out.println("Underflow");
            return -1;
        }
        int value = stack[top];
        top--;
        return value;
    }

    int peek() {
        if (top == -1) {
            System.out.println("Empty");
            return -1;
        }
        return stack[top];
    }

    boolean isEmpty() {
        return top == -1;
    }
}

class StackLinkedList {
    static class Node {
        int data;
        Node next;

        Node(int data) {
            this.data = data;
            this.next = null;
        }
    }

    Node top;

    void push(int value) {
        Node newNode = new Node(value);
        newNode.next = top;
        top = newNode;
    }

    int pop() {
        if (top == null) {
            System.out.println("Underflow");
            return -1;
        }
        int value = top.data;
        top = top.next;
        return value;
    }

    int peek() {
        if (top == null) {
            System.out.println("Empty");
            return -1;
        }
        return top.data;
    }

    boolean isEmpty() {
        return top == null;
    }
}

```

**python**

```python
class StackArray:
    def __init__(self, capacity):
        self.capacity = capacity
        self.stack = [0] * capacity
        self.top = -1

    def push(self, value):
        if self.top == self.capacity - 1:
            print("Overflow")
            return
        self.top += 1
        self.stack[self.top] = value

    def pop(self):
        if self.top == -1:
            print("Underflow")
            return -1
        value = self.stack[self.top]
        self.top -= 1
        return value

    def peek(self):
        if self.top == -1:
            print("Empty")
            return -1
        return self.stack[self.top]

    def is_empty(self):
        return self.top == -1


class Node:
    def __init__(self, data):
        self.data = data
        self.next = None


class StackLinkedList:
    def __init__(self):
        self.top = None

    def push(self, value):
        new_node = Node(value)
        new_node.next = self.top
        self.top = new_node

    def pop(self):
        if self.top is None:
            print("Underflow")
            return -1
        value = self.top.data
        self.top = self.top.next
        return value

    def peek(self):
        if self.top is None:
            print("Empty")
            return -1
        return self.top.data

    def is_empty(self):
        return self.top is None


if __name__ == "__main__":
    arr_stack = StackArray(5)
    arr_stack.push(10)
    arr_stack.push(20)
    arr_stack.push(30)
    print(f"Top: {arr_stack.peek()}")
    print(f"Popped: {arr_stack.pop()}")
    print(f"Popped: {arr_stack.pop()}")
    print(f"Popped: {arr_stack.pop()}")
    print("Empty" if arr_stack.is_empty() else "Not empty")
    arr_stack.pop()

    print("----")

    list_stack = StackLinkedList()
    list_stack.push(10)
    list_stack.push(20)
    list_stack.push(30)
    print(f"Top: {list_stack.peek()}")
    print(f"Popped: {list_stack.pop()}")
    print(f"Popped: {list_stack.pop()}")
    print(f"Popped: {list_stack.pop()}")
    print("Empty" if list_stack.is_empty() else "Not empty")
    list_stack.pop()

```

**csharp**

```csharp
using System;

class StackArray
{
    private int[] stack;
    private int top;
    private int capacity;

    public StackArray(int capacity)
    {
        this.capacity = capacity;
        stack = new int[capacity];
        top = -1;
    }

    public void Push(int value)
    {
        if (top == capacity - 1)
        {
            Console.WriteLine("Overflow");
            return;
        }
        top++;
        stack[top] = value;
    }

    public int Pop()
    {
        if (top == -1)
        {
            Console.WriteLine("Underflow");
            return -1;
        }
        int value = stack[top];
        top--;
        return value;
    }

    public int Peek()
    {
        if (top == -1)
        {
            Console.WriteLine("Empty");
            return -1;
        }
        return stack[top];
    }

    public bool IsEmpty()
    {
        return top == -1;
    }
}

class Node
{
    public int Data;
    public Node Next;

    public Node(int data)
    {
        Data = data;
        Next = null;
    }
}

class StackLinkedList
{
    private Node top;

    public void Push(int value)
    {
        Node newNode = new Node(value);
        newNode.Next = top;
        top = newNode;
    }

    public int Pop()
    {
        if (top == null)
        {
            Console.WriteLine("Underflow");
            return -1;
        }
        int value = top.Data;
        top = top.Next;
        return value;
    }

    public int Peek()
    {
        if (top == null)
        {
            Console.WriteLine("Empty");
            return -1;
        }
        return top.Data;
    }

    public bool IsEmpty()
    {
        return top == null;
    }
}

class Program
{
    static void Main()
    {
        StackArray arrStack = new StackArray(5);
        arrStack.Push(10);
        arrStack.Push(20);
        arrStack.Push(30);
        Console.WriteLine("Top: " + arrStack.Peek());
        Console.WriteLine("Popped: " + arrStack.Pop());
        Console.WriteLine("Popped: " + arrStack.Pop());
        Console.WriteLine("Popped: " + arrStack.Pop());
        Console.WriteLine(arrStack.IsEmpty() ? "Empty" : "Not empty");
        arrStack.Pop();

        Console.WriteLine("----");

        StackLinkedList listStack = new StackLinkedList();
        listStack.Push(10);
        listStack.Push(20);
        listStack.Push(30);
        Console.WriteLine("Top: " + listStack.Peek());
        Console.WriteLine("Popped: " + listStack.Pop());
        Console.WriteLine("Popped: " + listStack.Pop());
        Console.WriteLine("Popped: " + listStack.Pop());
        Console.WriteLine(listStack.IsEmpty() ? "Empty" : "Not empty");
        listStack.Pop();
    }
}

```

**go**

```go
package main

import "fmt"

type StackArray struct {
	stack    []int
	top      int
	capacity int
}

func newStackArray(capacity int) *StackArray {
	return &StackArray{stack: make([]int, capacity), top: -1, capacity: capacity}
}

func (s *StackArray) push(value int) {
	if s.top == s.capacity-1 {
		fmt.Println("Overflow")
		return
	}
	s.top++
	s.stack[s.top] = value
}

func (s *StackArray) pop() int {
	if s.top == -1 {
		fmt.Println("Underflow")
		return -1
	}
	value := s.stack[s.top]
	s.top--
	return value
}

func (s *StackArray) peek() int {
	if s.top == -1 {
		fmt.Println("Empty")
		return -1
	}
	return s.stack[s.top]
}

func (s *StackArray) isEmpty() bool {
	return s.top == -1
}

type Node struct {
	data int
	next *Node
}

type StackLinkedList struct {
	top *Node
}

func (s *StackLinkedList) push(value int) {
	newNode := &Node{data: value}
	newNode.next = s.top
	s.top = newNode
}

func (s *StackLinkedList) pop() int {
	if s.top == nil {
		fmt.Println("Underflow")
		return -1
	}
	value := s.top.data
	s.top = s.top.next
	return value
}

func (s *StackLinkedList) peek() int {
	if s.top == nil {
		fmt.Println("Empty")
		return -1
	}
	return s.top.data
}

func (s *StackLinkedList) isEmpty() bool {
	return s.top == nil
}

func main() {
	arrStack := newStackArray(5)
	arrStack.push(10)
	arrStack.push(20)
	arrStack.push(30)
	fmt.Println("Top:", arrStack.peek())
	fmt.Println("Popped:", arrStack.pop())
	fmt.Println("Popped:", arrStack.pop())
	fmt.Println("Popped:", arrStack.pop())
	if arrStack.isEmpty() {
		fmt.Println("Empty")
	} else {
		fmt.Println("Not empty")
	}
	arrStack.pop()

	fmt.Println("----")

	listStack := &StackLinkedList{}
	listStack.push(10)
	listStack.push(20)
	listStack.push(30)
	fmt.Println("Top:", listStack.peek())
	fmt.Println("Popped:", listStack.pop())
	fmt.Println("Popped:", listStack.pop())
	fmt.Println("Popped:", listStack.pop())
	if listStack.isEmpty() {
		fmt.Println("Empty")
	} else {
		fmt.Println("Not empty")
	}
	listStack.pop()
}

```

- `top` starts at -1 in `StackArray`. That way the first push lands at index 0.
- `push` checks `top == capacity − 1` before writing. This is the Overflow check.
- `pop` saves the top value first and only then moves `top` down. If you move first you return the wrong cell.
- In `StackLinkedList` a new node's `next` is set to the old `top` before `top` moves to the new node. Doing it the other way round loses the rest of the list.
- C++ has no garbage collector, so its `pop` deletes the removed node and the destructor frees what is left.
- Both halves print Top: 30, then Popped: 30, 20 and 10, then Empty and finally Underflow. This matches the dry run table.

> **Note:** Returning -1 only works when -1 can never be a real value. Real code throws an exception on an empty stack instead, which is what the built-in stacks do.

## 9. Built-in Stacks

In interviews you rarely write a stack class. Every language gives you one that is ready to use.

| Language | Type | push | pop | peek | empty check |
|---|---|---|---|---|---|
| C++ | `stack<int>` | push(x) | pop() returns nothing | top() | empty() |
| Java | `ArrayDeque<Integer>` | push(x) | pop() | peek() | isEmpty() |
| Python | `list` | append(x) | pop() | `stack[-1]` | `len(stack) == 0` |
| C# | `Stack<int>` | Push(x) | Pop() | Peek() | `Count == 0` |
| Go | slice `[]int` | append | re-slice | `s[len(s)-1]` | `len(s) == 0` |

The program below pushes 10, 20 and 30. It prints the top, pops once and prints the new top and the size.

**cpp**

```cpp
#include <iostream>
#include <stack>
using namespace std;

int main() {
    stack<int> st;
    st.push(10);
    st.push(20);
    st.push(30);
    cout << "Top: " << st.top() << endl;
    int popped = st.top();
    st.pop();
    cout << "Popped: " << popped << endl;
    cout << "Top: " << st.top() << endl;
    cout << "Size: " << st.size() << endl;
    cout << (st.empty() ? "Empty" : "Not empty") << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class Main {
    public static void main(String[] args) {
        Deque<Integer> stack = new ArrayDeque<>();
        stack.push(10);
        stack.push(20);
        stack.push(30);
        System.out.println("Top: " + stack.peek());
        int popped = stack.pop();
        System.out.println("Popped: " + popped);
        System.out.println("Top: " + stack.peek());
        System.out.println("Size: " + stack.size());
        System.out.println(stack.isEmpty() ? "Empty" : "Not empty");
    }
}

```

**python**

```python
if __name__ == "__main__":
    stack = []
    stack.append(10)
    stack.append(20)
    stack.append(30)
    print(f"Top: {stack[-1]}")
    popped = stack.pop()
    print(f"Popped: {popped}")
    print(f"Top: {stack[-1]}")
    print(f"Size: {len(stack)}")
    print("Empty" if len(stack) == 0 else "Not empty")

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Stack<int> stack = new Stack<int>();
        stack.Push(10);
        stack.Push(20);
        stack.Push(30);
        Console.WriteLine("Top: " + stack.Peek());
        int popped = stack.Pop();
        Console.WriteLine("Popped: " + popped);
        Console.WriteLine("Top: " + stack.Peek());
        Console.WriteLine("Size: " + stack.Count);
        Console.WriteLine(stack.Count == 0 ? "Empty" : "Not empty");
    }
}

```

**go**

```go
package main

import "fmt"

func main() {
	stack := []int{}
	stack = append(stack, 10)
	stack = append(stack, 20)
	stack = append(stack, 30)
	fmt.Println("Top:", stack[len(stack)-1])
	popped := stack[len(stack)-1]
	stack = stack[:len(stack)-1]
	fmt.Println("Popped:", popped)
	fmt.Println("Top:", stack[len(stack)-1])
	fmt.Println("Size:", len(stack))
	if len(stack) == 0 {
		fmt.Println("Empty")
	} else {
		fmt.Println("Not empty")
	}
}

```

- In C++ `pop()` returns nothing. Read `top()` first and then call `pop()`.
- In Java prefer `ArrayDeque` over the old `Stack` class. `Stack` locks itself on every call, so it is slower. It also extends `Vector` and lets you reach the middle.
- In Python always use `append` and `pop()` at the end. `pop(0)` removes from the front, which is O(n) and not LIFO.
- In Go a stack is just a slice. Pop reads the last element and then cuts it off with `stack[:len(stack)-1]`.
- The output is Top: 30, Popped: 30, Top: 20, Size: 2 and Not empty.

## 10. Time and Space Complexity

Every basic operation touches only the top. So none of them depends on how many values are inside.

| Operation | Time | Space | Why |
|---|---|---|---|
| push | O(1) | O(1) | Write one cell or link one node |
| pop | O(1) | O(1) | Read the top and move top once |
| peek | O(1) | O(1) | Read the top only |
| isEmpty | O(1) | O(1) | Compare top with -1 or null |
| search for a value | O(n) | O(1) | May have to look at every value |
| n pushes in a row | O(n) | O(n) | n values stored, one cell or node each |

Push on a dynamic array such as `vector` or `list` is **amortised O(1)**. Now and then the array is full and gets copied into a bigger one, which costs O(n). But this is rare enough that the average push stays O(1).

A fixed array stack reserves all `capacity` cells at the start, even when few are used. A linked list stack uses only what it needs, but each node also stores a `next` pointer.

## 11. Common Mistakes

These are the bugs beginners hit most often with stacks.

- **Popping an empty stack.** This crashes or returns garbage. Fix: check `isEmpty()` first. In Python `[].pop()` raises an IndexError.
- **Wrong Overflow check.** Writing `top == capacity` lets one push write past the end of the array. Fix: the stack is full when `top == capacity − 1`.
- **Starting top at 0.** Then the first push lands at index 1 and index 0 is never used. Fix: start `top` at -1 and increase it before writing.
- **Expecting C++ pop() to return the value.** `st.pop()` returns nothing. Fix: read `st.top()` first and then call `st.pop()`.
- **Popping from the wrong end.** Python `list.pop(0)` or a linked list that pushes at the tail gives FIFO order or O(n) pops. Fix: push and pop at the same end.
- **Losing the list on a linked push.** Moving `top` before setting `newNode.next` cuts off every older node. Fix: set `newNode.next = top` first, then move `top`.

## 12. When To Use It

Look for these signals in the problem statement.

- The **newest** or most recent item must be handled first, as in undo or back.
- Items come in **pairs that nest**, like brackets or HTML tags. The last opened must be the first closed.
- You need to **reverse** an order, such as reversing a string or a list.
- For each element you need the **next greater** or next smaller element. This uses a monotonic stack, where values inside stay in sorted order.
- You want to turn recursion into a loop. The program's own **call stack** is a stack, so DFS and backtracking can use an explicit one.

![Decision: if the newest item must be handled first and you only touch one end, use a stack. If both ends are needed, use a deque. Otherwise try a queue](images/stack-introduction/14-when-to-use-a7855362.png)

*Newest first and one end only means a stack.*

### Classic Problems

- Valid Parentheses, LeetCode 20
- Min Stack, LeetCode 155
- Evaluate Reverse Polish Notation, LeetCode 150
- Next Greater Element I, LeetCode 496
- Daily Temperatures, LeetCode 739

## 13. Key Takeaways

- A stack adds and removes items only at one end, called the top.
- It follows LIFO. Values pushed as 10, 20, 30 come out as 30, 20, 10.
- push, pop, peek and isEmpty all run in O(1) time.
- An array stack starts with `top = -1` and is full when `top == capacity − 1`.
- A linked list stack uses the head as the top and never overflows.
- Always check for an empty stack before pop or peek to avoid Underflow.
- Reach for a stack when the newest item must be handled first or when pairs nest.
