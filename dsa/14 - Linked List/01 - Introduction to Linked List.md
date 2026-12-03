# Introduction to Linked List

> Understand what linked lists are, how nodes connect, and how traversal works

Source: https://algorithmxlr8.io/dsa-topic/linked-list-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/linked-list-introduction-ab4d39a4d90cb1ac2b4b.mp4)

[![Video lesson](images/linked-list-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/linked-list-introduction-ab4d39a4d90cb1ac2b4b.mp4)

## Introduction

A **linked list** is a chain of small boxes called **nodes**. Each node holds one value and the address of the next node.

Think of a treasure hunt. Each clue gives you a prize and tells you where the next clue is hidden. The clues can be anywhere in the house. You can only find the fifth clue by following the first four.

Linked lists are the base of stacks, queues, hash map buckets and LRU caches. They are also one of the most asked topics in interviews, because every question tests how well you handle pointers.

By the end of this doc you will be able to build a linked list by hand, walk through it and insert a node by changing just two pointers.

![A singly linked list. head points to 88, then 92, 75 and 60, and 60 points to null](images/linked-list-introduction/01-overview-db1a53ed.png)

*A linked list of four marks. head is the way in and null marks the end.*

## 1. The Problem It Solves

Say you want to store the marks of five students: 85, 92, 78, 90 and 88. The usual choice is an **array**.

An array keeps all its elements in **one block of memory** with no gaps. Here each mark is a 4 byte int and the block starts at address 100. So index 0 sits at 100, index 1 at 104 and so on.

![Array of marks 85, 92, 78, 90, 88 stored at addresses 100, 104, 108, 112 and 116](images/linked-list-introduction/02-array-memory-d4a16ddb.png)

*The cells sit side by side, so the address of any index is one formula away.*

This is why arrays are fast to read. The address of index i is 100 + i × 4. For i = 3 that is 112, and the computer jumps there in O(1).

### Inserting in the Middle

Now a new mark 95 must go at index 2. The array has no free space between 92 and 78. So 78, 90 and 88 must each move one place to the right before 95 can be written.

![After inserting 95 at index 2 the array is 85, 92, 95, 78, 90, 88. The cells 78, 90 and 88 were shifted right](images/linked-list-introduction/03-array-insert-28b4d5ce.png)

*Inserting 95 at index 2 moves the 3 elements after it.*

Here only 3 elements moved. In an array of n elements an insert near the front moves almost all n of them. That is **O(n)** work for one insert. Deleting from the middle has the same cost because the gap must be closed.

### When the Array Is Full

A plain array has a fixed size. If all slots are used you must ask for a bigger block and copy every element into it. That copy is O(n) too.

So arrays are great for reading by index. They are awkward when items are added and removed in the middle all the time.

## 2. The Core Idea

A linked list stops asking for one big block. Each value gets its own small node **wherever memory is free**. The order is not kept by position. It is kept by **pointers**, where each node stores the address of the node that comes after it.

Because order lives in the pointers, changing the order means changing pointers. Nothing else has to move.

Take the list 88 → 92 → 75 → 60. We want 95 between 92 and 75. First we make a new node for 95 and point it at 75.

![List 88, 92, 75, 60. A new node 95 sits below and points to 75 while 92 still points to 75](images/linked-list-introduction/04-insert-link-new-adeca85c.png)

*First the new node points to 75. The list itself has not changed yet.*

Then we change the pointer of 92 so it points to 95 instead of 75. That is all.

![Final list head, 88, 92, 95, 75, 60, null with 95 highlighted](images/linked-list-introduction/05-insert-relink-90edb5cf.png)

*92 now points to 95, so the chain reads 88, 92, 95, 75, 60.*

> 💡 **In a linked list the order lives in the pointers.** To insert or delete next to a node you already have, change one or two pointers. No element moves.

Why does this work? A node only knows its own next node. Nodes 88, 75 and 60 never knew where 95 sits, and they do not need to. So the work is O(1) no matter how long the list is.

The price is reading. Without positions there is no formula for the address of the third node. You must follow the pointers from the start. We will see this cost in section 4.

## 3. Nodes and Pointers

Every node has two parts.

- `data` is the value you want to store, such as the mark 88.
- `next` is a **pointer** to the next node. A pointer is a variable that holds a memory address instead of a plain value. Java, Python, C# and Go call it a reference. It works the same way here.

The first node is the **head**. It is the only door into the list, so we always keep a variable that points to it. The last node is the **tail**. Its `next` is **null**, which means no node comes after it.

### How Memory Really Looks

Suppose the four nodes were created at addresses 100, 400, 250 and 630. They are not side by side and not even in order. Only the `next` values tie them together.

![Four nodes. addr 100 holds 88 with next 400. addr 400 holds 92 with next 250. addr 250 holds 75 with next 630. addr 630 holds 60 with next null](images/linked-list-introduction/06-node-memory-61a686e5.png)

*Each node stores its value and the address of the next node.*

| Address | data | next | Meaning |
|---|---|---|---|
| 100 | 88 | 400 | head, go to 400 |
| 400 | 92 | 250 | go to 250 |
| 250 | 75 | 630 | go to 630 |
| 630 | 60 | null | tail, the list ends |

Read the table from the head. 100 sends you to 400, then 250, then 630. The chain gives the order 88, 92, 75, 60 even though 250 comes before 400 in memory.

### Building the List in Code

In code we create each node and then set the `next` pointers by hand. The names `first`, `second`, `third` and `fourth` hold the four nodes.

- `first.next = second` links 88 to 92.
- `second.next = third` links 92 to 75.
- `third.next = fourth` links 75 to 60.
- `fourth.next` stays null from the constructor, so 60 is the tail.

> **Note:** A real program never sees addresses like 100 or 400. They are made up here to show that nodes can sit anywhere in memory.

## 4. Traversal

**Traversal** means visiting every node once, from head to tail. It is how you print, count, search or sum a linked list.

We use a helper pointer called `curr`, short for current. It starts at the head. At each step we use `curr.data` and then move with `curr = curr.next`. When `curr` becomes null we have passed the tail and we stop.

### Why There Is No Index

An array finds index 3 with one formula. A linked list has no formula because the nodes are scattered. To reach the 4th node you start at the head and make 3 hops.

![head to 1st node 88, hop 1 to 2nd node 92, hop 2 to 3rd node 75, hop 3 to 4th node 60](images/linked-list-introduction/07-hops-75e6c430.png)

*Reaching the 4th node takes 3 hops from the head.*

In general the k-th node needs k − 1 hops. In a list of n nodes the last one needs n − 1 hops, so reading by position is **O(n)**.

> 💡 **Never move `head` to walk the list.** Copy it into `curr` and move `curr`, or you lose the start of the list.

## 5. Step by Step Example

Let us count the nodes of 88 → 92 → 75 → 60 by hand. This is the `countNodes` function from the code. `count` starts at 0 and `curr` starts at the head.

### Start at the Head

`curr` points to 88 and `count = 0`. `curr` is not null, so the loop runs.

![curr points to the first node 88 in the list 88, 92, 75, 60, null](images/linked-list-introduction/08-trace-start-b61241f3.png)

*curr starts at the head node 88.*

### Walk Through the Middle

In the first round `count` becomes 1 and `curr` moves to 92. In the second round `count` becomes 2 and `curr` moves to 75.

![88 and 92 are done. curr points to 75 while 60 and null are not reached](images/linked-list-introduction/09-trace-middle-678fa69f.png)

*After two rounds count is 2 and curr is on 75.*

In the third round `count` becomes 3 and `curr` moves to 60. In the fourth round `count` becomes 4 and `curr` moves to null.

### Reach Null and Stop

Now `curr` is null, so the loop stops. The function returns **4**.

![All four nodes 88, 92, 75 and 60 are done and curr points to null](images/linked-list-introduction/10-trace-end-aea965e8.png)

*curr reaches null after the tail, so the loop ends with count 4.*

| Round | curr at start | count after | curr moves to |
|---|---|---|---|
| 1 | 88 | 1 | 92 |
| 2 | 92 | 2 | 75 |
| 3 | 75 | 3 | 60 |
| 4 | 60 | 4 | null |
| stop | null | 4 | loop ends |

Each node was visited exactly once. 4 nodes took 4 rounds, so traversal is O(n).

### Insert 95 After 92

Next the code calls `insertAfter(second, 95)`. `prev` is the node 92.

| Line | What changes | List after the line |
|---|---|---|
| node = new Node(95) | 95 exists alone | 88 → 92 → 75 → 60 |
| node.next = prev.next | 95 points to 75 | 88 → 92 → 75 → 60 |
| prev.next = node | 92 points to 95 | 88 → 92 → 95 → 75 → 60 |

Counting again now gives **5**. The program prints exactly these two lists and counts.

## 6. Types of Linked Lists

So far each node had one pointer that goes forward. Changing how the pointers are set up gives three common types.

### Singly Linked List

Each node has one pointer, `next`. You can only move forward. This is the list from the earlier sections and it is the one most interview questions use.

It is used for stacks, simple queues and any task where you only walk forward.

### Doubly Linked List

Each node has two pointers. `next` points to the node after it and `prev` points to the node before it. The head has `prev` = null and the tail has `next` = null.

![Doubly linked list null, 88, 92, 75, null with arrows both ways between neighbours](images/linked-list-introduction/11-doubly-9b1fee2d.png)

*Each node links to both neighbours, so you can walk either way.*

You can now walk backward from the tail. You can also delete a node when you only hold that node, because it knows its own previous node. The cost is one extra pointer in every node.

It is used for back and forward in a browser and for previous and next in a music player. Undo and redo and LRU caches use it too.

### Circular Linked List

The tail does not point to null. It points back to the head, so the nodes form a ring.

![Circular list head, 88, 92, 75 and 75 points back to 88](images/linked-list-introduction/12-circular-43c4f102.png)

*The tail 75 points back to the head 88, so the list forms a loop.*

A circular list has no null to stop at. So a loop that waits for null never ends. Instead you stop when `curr` comes back to the head.

It is used for round robin CPU scheduling, turn order in games and playlists on repeat.

| Type | Pointers per node | Last node points to | Can walk |
|---|---|---|---|
| Singly | 1: next | null | forward only |
| Doubly | 2: next and prev | null | forward and backward |
| Circular | 1: next | the head | forward in a loop |

### Doubly and Circular in Code

This program builds the doubly list 88 ⇄ 92 ⇄ 75 and prints it both ways. Then it builds a circular list 88 → 92 → 75 and prints one full round. A new `CNode` points to itself, which is a ring of one node.

**cpp**

```cpp
#include <iostream>
using namespace std;

class DNode {
public:
    int data;
    DNode* next;
    DNode* prev;

    DNode(int data) {
        this->data = data;
        this->next = nullptr;
        this->prev = nullptr;
    }
};

class CNode {
public:
    int data;
    CNode* next;

    CNode(int data) {
        this->data = data;
        this->next = this;
    }
};

void printForward(DNode* head) {
    for (DNode* curr = head; curr != nullptr; curr = curr->next) {
        cout << curr->data << " -> ";
    }
    cout << "null" << endl;
}

void printBackward(DNode* tail) {
    for (DNode* curr = tail; curr != nullptr; curr = curr->prev) {
        cout << curr->data << " -> ";
    }
    cout << "null" << endl;
}

void printCircle(CNode* head) {
    CNode* curr = head;
    do {
        cout << curr->data << " -> ";
        curr = curr->next;
    } while (curr != head);
    cout << "back to " << head->data << endl;
}

int main() {
    DNode* a = new DNode(88);
    DNode* b = new DNode(92);
    DNode* c = new DNode(75);
    a->next = b;
    b->prev = a;
    b->next = c;
    c->prev = b;
    printForward(a);
    printBackward(c);

    CNode* x = new CNode(88);
    CNode* y = new CNode(92);
    CNode* z = new CNode(75);
    x->next = y;
    y->next = z;
    z->next = x;
    printCircle(x);
    return 0;
}
```

**java**

```java
public class Main {
    static class DNode {
        int data;
        DNode next;
        DNode prev;

        DNode(int data) {
            this.data = data;
            this.next = null;
            this.prev = null;
        }
    }

    static class CNode {
        int data;
        CNode next;

        CNode(int data) {
            this.data = data;
            this.next = this;
        }
    }

    static void printForward(DNode head) {
        StringBuilder sb = new StringBuilder();
        for (DNode curr = head; curr != null; curr = curr.next) {
            sb.append(curr.data).append(" -> ");
        }
        System.out.println(sb.append("null"));
    }

    static void printBackward(DNode tail) {
        StringBuilder sb = new StringBuilder();
        for (DNode curr = tail; curr != null; curr = curr.prev) {
            sb.append(curr.data).append(" -> ");
        }
        System.out.println(sb.append("null"));
    }

    static void printCircle(CNode head) {
        StringBuilder sb = new StringBuilder();
        CNode curr = head;
        do {
            sb.append(curr.data).append(" -> ");
            curr = curr.next;
        } while (curr != head);
        System.out.println(sb.append("back to ").append(head.data));
    }

    public static void main(String[] args) {
        DNode a = new DNode(88);
        DNode b = new DNode(92);
        DNode c = new DNode(75);
        a.next = b;
        b.prev = a;
        b.next = c;
        c.prev = b;
        printForward(a);
        printBackward(c);

        CNode x = new CNode(88);
        CNode y = new CNode(92);
        CNode z = new CNode(75);
        x.next = y;
        y.next = z;
        z.next = x;
        printCircle(x);
    }
}
```

**python**

```python
class DNode:
    def __init__(self, data):
        self.data = data
        self.next = None
        self.prev = None


class CNode:
    def __init__(self, data):
        self.data = data
        self.next = self


def print_forward(head):
    parts = []
    curr = head
    while curr is not None:
        parts.append(str(curr.data))
        curr = curr.next
    print(" -> ".join(parts + ["null"]))


def print_backward(tail):
    parts = []
    curr = tail
    while curr is not None:
        parts.append(str(curr.data))
        curr = curr.prev
    print(" -> ".join(parts + ["null"]))


def print_circle(head):
    parts = []
    curr = head
    while True:
        parts.append(str(curr.data))
        curr = curr.next
        if curr is head:
            break
    print(" -> ".join(parts + ["back to " + str(head.data)]))


if __name__ == "__main__":
    a = DNode(88)
    b = DNode(92)
    c = DNode(75)
    a.next = b
    b.prev = a
    b.next = c
    c.prev = b
    print_forward(a)
    print_backward(c)

    x = CNode(88)
    y = CNode(92)
    z = CNode(75)
    x.next = y
    y.next = z
    z.next = x
    print_circle(x)
```

**csharp**

```csharp
using System;
using System.Text;

class DNode
{
    public int data;
    public DNode next;
    public DNode prev;

    public DNode(int data)
    {
        this.data = data;
        this.next = null;
        this.prev = null;
    }
}

class CNode
{
    public int data;
    public CNode next;

    public CNode(int data)
    {
        this.data = data;
        this.next = this;
    }
}

class Program
{
    static void PrintForward(DNode head)
    {
        StringBuilder sb = new StringBuilder();
        for (DNode curr = head; curr != null; curr = curr.next)
        {
            sb.Append(curr.data).Append(" -> ");
        }
        Console.WriteLine(sb.Append("null").ToString());
    }

    static void PrintBackward(DNode tail)
    {
        StringBuilder sb = new StringBuilder();
        for (DNode curr = tail; curr != null; curr = curr.prev)
        {
            sb.Append(curr.data).Append(" -> ");
        }
        Console.WriteLine(sb.Append("null").ToString());
    }

    static void PrintCircle(CNode head)
    {
        StringBuilder sb = new StringBuilder();
        CNode curr = head;
        do
        {
            sb.Append(curr.data).Append(" -> ");
            curr = curr.next;
        } while (curr != head);
        Console.WriteLine(sb.Append("back to ").Append(head.data).ToString());
    }

    static void Main()
    {
        DNode a = new DNode(88);
        DNode b = new DNode(92);
        DNode c = new DNode(75);
        a.next = b;
        b.prev = a;
        b.next = c;
        c.prev = b;
        PrintForward(a);
        PrintBackward(c);

        CNode x = new CNode(88);
        CNode y = new CNode(92);
        CNode z = new CNode(75);
        x.next = y;
        y.next = z;
        z.next = x;
        PrintCircle(x);
    }
}
```

**go**

```go
package main

import "fmt"

type DNode struct {
	data int
	next *DNode
	prev *DNode
}

type CNode struct {
	data int
	next *CNode
}

func newCNode(data int) *CNode {
	node := &CNode{data: data}
	node.next = node
	return node
}

func printForward(head *DNode) {
	for curr := head; curr != nil; curr = curr.next {
		fmt.Print(curr.data, " -> ")
	}
	fmt.Println("null")
}

func printBackward(tail *DNode) {
	for curr := tail; curr != nil; curr = curr.prev {
		fmt.Print(curr.data, " -> ")
	}
	fmt.Println("null")
}

func printCircle(head *CNode) {
	curr := head
	for {
		fmt.Print(curr.data, " -> ")
		curr = curr.next
		if curr == head {
			break
		}
	}
	fmt.Println("back to", head.data)
}

func main() {
	a := &DNode{data: 88}
	b := &DNode{data: 92}
	c := &DNode{data: 75}
	a.next = b
	b.prev = a
	b.next = c
	c.prev = b
	printForward(a)
	printBackward(c)

	x := newCNode(88)
	y := newCNode(92)
	z := newCNode(75)
	x.next = y
	y.next = z
	z.next = x
	printCircle(x)
}
```

The output is `88 -> 92 -> 75 -> null`, then `75 -> 92 -> 88 -> null`, then `88 -> 92 -> 75 -> back to 88`. `printCircle` prints first and checks afterwards, so the head is printed once and the loop stops when `curr` is the head again.

## 7. Code Implementation

This program builds the list 88 → 92 → 75 → 60 by hand. `printList` prints it and `countNodes` counts its nodes. `insertAfter` puts a new value right after a given node. `main` runs the dry run from section 5.

C# uses PascalCase method names. Python uses snake_case names. Go builds nodes with a small `newNode` function.

**cpp**

```cpp
#include <iostream>
using namespace std;

class Node {
public:
    int data;
    Node* next;

    Node(int data) {
        this->data = data;
        this->next = nullptr;
    }
};

void printList(Node* head) {
    Node* curr = head;
    while (curr != nullptr) {
        cout << curr->data << " -> ";
        curr = curr->next;
    }
    cout << "null" << endl;
}

int countNodes(Node* head) {
    int count = 0;
    Node* curr = head;
    while (curr != nullptr) {
        count++;
        curr = curr->next;
    }
    return count;
}

void insertAfter(Node* prev, int value) {
    Node* node = new Node(value);
    node->next = prev->next;
    prev->next = node;
}

int main() {
    Node* first = new Node(88);
    Node* second = new Node(92);
    Node* third = new Node(75);
    Node* fourth = new Node(60);

    first->next = second;
    second->next = third;
    third->next = fourth;

    Node* head = first;
    printList(head);
    cout << "count = " << countNodes(head) << endl;

    insertAfter(second, 95);
    printList(head);
    cout << "count = " << countNodes(head) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static class Node {
        int data;
        Node next;

        Node(int data) {
            this.data = data;
            this.next = null;
        }
    }

    static void printList(Node head) {
        StringBuilder sb = new StringBuilder();
        Node curr = head;
        while (curr != null) {
            sb.append(curr.data).append(" -> ");
            curr = curr.next;
        }
        sb.append("null");
        System.out.println(sb);
    }

    static int countNodes(Node head) {
        int count = 0;
        Node curr = head;
        while (curr != null) {
            count++;
            curr = curr.next;
        }
        return count;
    }

    static void insertAfter(Node prev, int value) {
        Node node = new Node(value);
        node.next = prev.next;
        prev.next = node;
    }

    public static void main(String[] args) {
        Node first = new Node(88);
        Node second = new Node(92);
        Node third = new Node(75);
        Node fourth = new Node(60);

        first.next = second;
        second.next = third;
        third.next = fourth;

        Node head = first;
        printList(head);
        System.out.println("count = " + countNodes(head));

        insertAfter(second, 95);
        printList(head);
        System.out.println("count = " + countNodes(head));
    }
}
```

**python**

```python
class Node:
    def __init__(self, data):
        self.data = data
        self.next = None


def print_list(head):
    parts = []
    curr = head
    while curr is not None:
        parts.append(str(curr.data))
        curr = curr.next
    parts.append("null")
    print(" -> ".join(parts))


def count_nodes(head):
    count = 0
    curr = head
    while curr is not None:
        count += 1
        curr = curr.next
    return count


def insert_after(prev, value):
    node = Node(value)
    node.next = prev.next
    prev.next = node


if __name__ == "__main__":
    first = Node(88)
    second = Node(92)
    third = Node(75)
    fourth = Node(60)

    first.next = second
    second.next = third
    third.next = fourth

    head = first
    print_list(head)
    print("count =", count_nodes(head))

    insert_after(second, 95)
    print_list(head)
    print("count =", count_nodes(head))
```

**csharp**

```csharp
using System;
using System.Text;

class Node
{
    public int data;
    public Node next;

    public Node(int data)
    {
        this.data = data;
        this.next = null;
    }
}

class Program
{
    static void PrintList(Node head)
    {
        StringBuilder sb = new StringBuilder();
        Node curr = head;
        while (curr != null)
        {
            sb.Append(curr.data).Append(" -> ");
            curr = curr.next;
        }
        sb.Append("null");
        Console.WriteLine(sb.ToString());
    }

    static int CountNodes(Node head)
    {
        int count = 0;
        Node curr = head;
        while (curr != null)
        {
            count++;
            curr = curr.next;
        }
        return count;
    }

    static void InsertAfter(Node prev, int value)
    {
        Node node = new Node(value);
        node.next = prev.next;
        prev.next = node;
    }

    static void Main()
    {
        Node first = new Node(88);
        Node second = new Node(92);
        Node third = new Node(75);
        Node fourth = new Node(60);

        first.next = second;
        second.next = third;
        third.next = fourth;

        Node head = first;
        PrintList(head);
        Console.WriteLine("count = " + CountNodes(head));

        InsertAfter(second, 95);
        PrintList(head);
        Console.WriteLine("count = " + CountNodes(head));
    }
}
```

**go**

```go
package main

import "fmt"

type Node struct {
	data int
	next *Node
}

func newNode(data int) *Node {
	return &Node{data: data, next: nil}
}

func printList(head *Node) {
	curr := head
	for curr != nil {
		fmt.Print(curr.data, " -> ")
		curr = curr.next
	}
	fmt.Println("null")
}

func countNodes(head *Node) int {
	count := 0
	curr := head
	for curr != nil {
		count++
		curr = curr.next
	}
	return count
}

func insertAfter(prev *Node, value int) {
	node := newNode(value)
	node.next = prev.next
	prev.next = node
}

func main() {
	first := newNode(88)
	second := newNode(92)
	third := newNode(75)
	fourth := newNode(60)

	first.next = second
	second.next = third
	third.next = fourth

	head := first
	printList(head)
	fmt.Println("count =", countNodes(head))

	insertAfter(second, 95)
	printList(head)
	fmt.Println("count =", countNodes(head))
}
```

Output:

| Line | Printed |
|---|---|
| 1 | 88 -> 92 -> 75 -> 60 -> null |
| 2 | count = 4 |
| 3 | 88 -> 92 -> 95 -> 75 -> 60 -> null |
| 4 | count = 5 |

- The `Node` constructor sets `next` to null. A new node is always a tail until something links it.
- `printList` and `countNodes` copy `head` into `curr` and move only `curr`. The loop runs while `curr` is not null.
- `curr = curr.next` is the one line that moves forward. Forget it and the loop never ends.
- In `insertAfter` the order of the two lines matters. `node.next = prev.next` saves the rest of the list first. Only then does `prev.next = node` hook the new node in.
- `head` never changes in this program, because the insert happens after the second node and not before the first.

## 8. Time and Space Complexity

Any work that needs a position or a value must walk from the head, so it is O(n). Work next to a node you already hold only changes pointers, so it is O(1).

| Operation | Time | Space | Why |
|---|---|---|---|
| Access the k-th node | O(n) | O(1) | k − 1 hops from the head |
| Search for a value | O(n) | O(1) | may check every node |
| Traverse or count | O(n) | O(1) | each node is visited once |
| Insert at the head | O(1) | O(1) | new node points to old head |
| Insert after a known node | O(1) | O(1) | two pointer changes |
| Insert at position k | O(n) | O(1) | walk to k first, then link in O(1) |
| Delete after a known node | O(1) | O(1) | prev.next skips one node |
| Insert at the tail | O(n) or O(1) | O(1) | O(1) only if a tail pointer is kept |

The list itself uses O(n) space for n nodes. Each node also pays for its pointer. A doubly linked list pays for two.

### Array vs Linked List

| Point | Array | Linked list |
|---|---|---|
| Read by index | O(1) | O(n) |
| Insert or delete in the middle | O(n), elements shift | O(1) once you hold the node before |
| Insert at the front | O(n) | O(1) |
| Memory layout | one block, no gaps | nodes anywhere, joined by pointers |
| Extra memory | none per element | one or two pointers per node |
| Size | fixed, a dynamic array grows by copying | grows one node at a time |

Neither one is better in every case. Arrays win when you read by position a lot. Linked lists win when you add and remove next to nodes you already hold.

> **Note:** Arrays are also faster to scan in practice. Neighbouring cells sit together in memory, so the CPU cache loads them in bulk. Linked list nodes are scattered and each hop can be a slow memory read.

## 9. Common Mistakes

These are the bugs beginners hit most often with linked lists.

- **Linking in the wrong order.** Writing `prev.next = node` first loses the address of 75 and the rest of the list. Fix: set `node.next = prev.next` first and then `prev.next = node`.
- **Moving head during a walk.** After the loop `head` is null and the list is lost. Fix: walk with a copy called `curr`.
- **Reading through a null pointer.** Calling `curr.next.data` when `curr.next` is null crashes the program. Fix: check for null before you read a node.
- **Forgetting `curr = curr.next`.** The loop stays on one node forever. Fix: make the move the last line of every loop.
- **Waiting for null in a circular list.** There is no null, so the loop never ends. Fix: stop when `curr` is back at the head.
- **Updating only next in a doubly list.** The backward chain breaks. Fix: every change to `next` needs the matching change to `prev`.

## 10. When To Use It

Look for these signals in the problem.

- Items are added or removed at the front or next to a known item many times.
- The number of items is not known in advance and changes often.
- You only need to go through the items in order and never jump to a position.
- The question hands you a `head` node, as most LeetCode list problems do.
- You need fast removal from the middle together with a hash map, as in an LRU cache.

If the problem mostly reads by index or does binary search, use an array instead.

### Classic Problems

- Reverse Linked List, LeetCode 206
- Middle of the Linked List, LeetCode 876
- Merge Two Sorted Lists, LeetCode 21
- Linked List Cycle, LeetCode 141
- Remove Nth Node From End of List, LeetCode 19

## 11. Key Takeaways

- A linked list is a chain of nodes. Each node holds `data` and a `next` pointer to the following node.
- The head is the only way in. The tail points to null, which marks the end.
- Nodes can sit anywhere in memory. The order lives only in the pointers.
- Reading the k-th node needs k − 1 hops, so access and search are O(n).
- Inserting or deleting next to a node you hold is O(1). Link the new node first, then hook it in.
- Doubly lists add a `prev` pointer to walk backward. Circular lists point the tail back to the head.
- Walk with a `curr` copy of head and stop at null, or at the head in a circular list.
