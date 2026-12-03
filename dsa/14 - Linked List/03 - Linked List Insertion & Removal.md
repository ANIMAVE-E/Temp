# Linked List Insertion & Removal

*Linked List › Insertion & Removal*

Source: https://algorithmxlr8.io/dsa-topic/linked-list-insertion-removal

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/linked-list-insertion-removal-d571df6c9acbc85aa355.mp4)

[![Video lesson](images/linked-list-insertion-removal/video-poster.webp)](https://media.algorithmxlr8.io/dsa/linked-list-insertion-removal-d571df6c9acbc85aa355.mp4)

## Introduction

**Insertion** means adding a new node to a linked list. **Removal** means taking a node out. Both are done by changing a few **pointers**, and no data ever moves.

Think of a treasure hunt where every clue tells you where the next clue is hidden. To add a new clue in the middle, you only rewrite the clue before it and make the new clue point to the next one. Nothing else in the park moves.

These two operations are the reason linked lists exist. Stacks, queues and LRU caches are built on them. So are many interview questions. Most linked list bugs come from doing these pointer changes in the wrong order.

By the end of this doc you will be able to add or remove a node anywhere in a list without losing a single node.

![A linked list 22, 35, 48, 61 with head pointing at 22 and the last node pointing to null](images/linked-list-insertion-removal/01-overview-5ee28287.png)

*The list we use through this doc. head points to 22 and 61 points to null.*

## 1. The Problem It Solves

In an array the elements sit side by side in memory. To put a new value in the middle, every element after that spot must move one place right to make a gap.

Take `arr = [10, 20, 30, 40]` and insert 99 at index 2. The values 30 and 40 each shift one step right. The result is `[10, 20, 99, 30, 40]`.

![Array 10, 20, 99, 30, 40 after inserting 99 at index 2. 10 and 20 stay while 30 and 40 shifted right](images/linked-list-insertion-removal/02-array-shift-bfa3cfb3.png)

*Inserting 99 at index 2 forces 30 and 40 to move one step right.*

### Why Shifting Is Slow

Here only 2 elements moved. In the worst case every element moves. Inserting at index 0 of an array with n elements shifts all n of them, so one insert costs **O(n)**.

Removal has the same problem in reverse. Deleting `arr[0]` shifts every other element one step left to close the gap.

If a program adds and removes items near the front again and again, this shifting adds up. A list of 100,000 items can need about 100,000 moves for each insert at the front.

## 2. The Core Idea

A linked list does not keep its nodes side by side. Each **node** stores a value and a **pointer** to the next node. A pointer is just the address of another node. The order of the list lives only in these pointers.

So to insert 99 between 20 and 30 in the list 10 → 20 → 30 → 40, nobody moves. We change two pointers and the job is done.

![Node 99 sits between 20 and 30. The link from 99 to 30 is set first and the link from 20 to 99 is set second. The old link from 20 to 30 goes away](images/linked-list-insertion-removal/03-core-idea-657f831d.png)

*Insert 99 with two pointer changes. First 99.next = 30, then 20.next = 99.*

First we point the new node at 30 with `99.next = 30`. Then we point 20 at the new node with `20.next = 99`. The old link from 20 to 30 is simply overwritten.

> 💡 **Link the new node to the rest of the list first. Only then point the previous node at it.**

Why does the order matter? Before the change, `20.next` is the only pointer that knows where 30 is. If we overwrite it first, we lose the way to 30 and 40.

![20.next was set to 99 first. 99 points to null and no pointer reaches 30 and 40 any more](images/linked-list-insertion-removal/04-lost-node-3798447b.png)

*Wrong order. Once 20.next changes, nothing points to 30 any more.*

Removal works the same way in reverse. To remove a node we make the node before it skip over it. That is again one pointer change.

Each pointer change is O(1) no matter how long the list is. The only slow part is finding the right spot, and the next section shows how.

## 3. How It Works

Let us fix the words first. We use the list 22 → 35 → 48 → 61 from the introduction.

- **Node**: one box with two parts. `data` holds the value and `next` holds the pointer to the following node.
- **head**: a pointer to the first node. It is the only way into the list. Here head points to 22.
- **null**: a special value that means there is no node. The last node 61 has `next = null`. An empty list has `head = null`.
- **walker**: a temporary pointer that starts at head and moves one node at a time with `walker = walker.next`. Other books call it `current` or `temp`.
- **Predecessor**: the node just before a given spot. Node 35 is the predecessor of 48.

### Why We Stop One Node Early

A node only knows the node after it. It has no pointer back to the node before it. A list like this is called a **singly linked list**.

Every insert or remove changes the `next` of the predecessor. So the walker must stop **on the predecessor** and not on the target. Once it walks onto the target, there is no way back.

> **Note:** Every operation in this doc follows one plan. Walk to the predecessor, then change one or two pointers. The front of the list has no predecessor, so there we change `head` itself.

## 4. Insertion

A new node can go at the front, at the back or at a position in the middle. Each example below starts from the same list 22 → 35 → 48 → 61.

### Insert at the Front

We want to insert 9 at the beginning. The new node has no predecessor, so `head` plays that role.

- `newNode.next = head`. Now 9 points to 22. The new node is linked in, but head still points to 22.
- `head = newNode`. Now head points to 9 and the list is 9 → 22 → 35 → 48 → 61.

![The new node 9 is now the head and points to the old head 22, then to 35, 48, 61 and null](images/linked-list-insertion-removal/05-insert-front-5beef183.png)

*Insert at the front. Two pointer changes and no walking.*

No walking is needed, so this is **O(1)** even for a list of a million nodes. It also works on an empty list. There `newNode.next` becomes null and head points to the new node.

### Insert at the Back

We want to add 74 at the end. The list only gives us head, so we must walk from head to the last node. The last node is the one whose `next` is null.

The walker starts at 22 and moves to 35, then 48, then 61. At 61 `walker.next` is null, so it stops. That took 3 moves.

Now set `walker.next = newNode`. The new node already has `next = null`, so it becomes the new last node.

![The walker stops on 61 and 61 now points to the new node 74. 74 points to null](images/linked-list-insertion-removal/06-insert-back-19b8f1dd.png)

*Insert at the back. Walk to the last node 61 and link 74 after it.*

The walk takes n − 1 moves, so this is **O(n)**. If the list is empty there is no last node. Then the new node simply becomes the head.

### Insert at a Position

We want to insert 99 at **position 3**. Positions count from 1, so after the insert 99 must be the third node. It goes between 35 and 48.

The predecessor is the node at position 2, which is 35. The walker starts on head at position 1. It moves position − 2 = 1 time and stops on 35.

- `newNode.next = walker.next`. Now 99 points to 48.
- `walker.next = newNode`. Now 35 points to 99 and the list is 22 → 35 → 99 → 48 → 61.

![The walker stops on 35. 35 points to the new node 99 and 99 points to 48, then 61 and null](images/linked-list-insertion-removal/07-insert-middle-336c5f57.png)

*Insert at position 3. Stop on 35 and link 99 between 35 and 48.*

> 💡 **To insert at position p, stop the walker on position p − 1.** Then do `newNode.next = walker.next` before `walker.next = newNode`.

Position 1 has no predecessor, so it is the same as insert at the front. In our code a position past the end puts the node at the back.

## 5. Removal

Removal is insertion in reverse. We make the list skip over a node so that no pointer reaches it any more.

What happens to the skipped node depends on the language. Java, Python, C# and Go have a **garbage collector** that frees memory nobody points to. In C++ you must free it yourself with `delete`, or the memory leaks.

### Remove From the Front

We want to remove the first node 22. head is the only pointer that reaches 22.

Write `head = head.next`. head now points to 35 and nothing points to 22, so 22 is gone from the list.

![22 is removed and head now points to 35, then 48, 61 and null](images/linked-list-insertion-removal/08-remove-front-02b1cad1.png)

*Remove from the front. Move head one step forward.*

There is no walking, so this is **O(1)**. On an empty list there is nothing to remove. So check `head != null` first.

### Remove From the Back

We want to remove the last node 61. To do that we must set `48.next = null`. So the walker must stop on 48, the second last node.

Walk while `walker.next.next != null`. At 22 the node two steps ahead is 48, so move. At 35 it is 61, so move. At 48 it is null, so stop.

Then set `walker.next = null`. 48 is now the last node.

![The walker stops on 48. 48 now points to null and the old link to 61 is cut](images/linked-list-insertion-removal/09-remove-back-b065f9c1.png)

*Remove from the back. Stop on the second last node 48 and set its next to null.*

This walk is **O(n)**. A list with one node has no second last node. There we simply set `head = null`.

### Remove a Value From the Middle

We want to remove the node with value 48. Again we need its predecessor.

Walk while `walker.next` is not null and `walker.next.data != 48`. At 22 the next value is 35, so move. At 35 the next value is 48, so stop. The walker is on 35.

Now skip the target with `walker.next = walker.next.next`. 35 points to 61 and the list is 22 → 35 → 61.

![The walker stops on 35. 35 now points to 61 and 48 is skipped](images/linked-list-insertion-removal/10-remove-middle-86541c6c.png)

*Remove 48. Point its predecessor 35 straight at 61.*

If the walker reaches the last node without a match, the value is not in the list and nothing changes. If head itself holds the value, there is no predecessor. Then we remove from the front.

> **Note:** Many solutions add a **dummy node** before head. Then even the first real node has a predecessor and the head special case disappears. At the end return `dummy.next` as the new head.

## 6. Step by Step Example

Now let us run one list through seven operations in a row. This is exactly what `main` does in the code below. We start from 22 → 35 → 48 → 61.

| Step | Operation | Walker stops on | Pointer change | List after |
|---|---|---|---|---|
| 0 | start | no walk | none | 22 → 35 → 48 → 61 |
| 1 | `insertAtPosition(3, 99)` | 35 after 1 move | 99.next = 48   35.next = 99 | 22 → 35 → 99 → 48 → 61 |
| 2 | `removeValue(48)` | 99 after 2 moves | 99.next = 61 | 22 → 35 → 99 → 61 |
| 3 | `insertFront(9)` | no walk | 9.next = 22   head = 9 | 9 → 22 → 35 → 99 → 61 |
| 4 | `insertBack(74)` | 61 after 4 moves | 61.next = 74 | 9 → 22 → 35 → 99 → 61 → 74 |
| 5 | `removeFront()` | no walk | head = 22 | 22 → 35 → 99 → 61 → 74 |
| 6 | `removeBack()` | 61 after 3 moves | 61.next = null | 22 → 35 → 99 → 61 |
| 7 | `removeValue(35)` | 22 after 0 moves | 22.next = 99 | **22 → 99 → 61** |

### Insert 99 at Position 3

Position 3 means the walker stops on position 2. It moves once from 22 to 35. Then 99 takes 48 as its next and 35 takes 99 as its next. The list is 22 → 35 → 99 → 48 → 61.

### Remove 48

Now 48 sits one place later than before. The walker looks at the value after each node. After 22 comes 35 and after 35 comes 99, so it moves twice. After 99 comes 48, so it stops on 99.

Then `walker.next = walker.next.next` makes 99 point to 61. The list is 22 → 35 → 99 → 61.

![The walker stops on 99. 99 now points to 61 and 48 is skipped](images/linked-list-insertion-removal/11-dry-run-remove-48-11c0d205.png)

*Step 2. The walker stops on 99 and 48 is skipped.*

### Add at Both Ends

`insertFront(9)` needs no walk. 9 points to 22 and head moves to 9.

Then `insertBack(74)` walks from 9 to 61 in 4 moves and links 74 after 61. The list is 9 → 22 → 35 → 99 → 61 → 74.

### Remove From Both Ends

`removeFront()` moves head from 9 to 22. Then `removeBack()` walks to the second last node. The walker goes from 22 to 35 to 99 to 61 in 3 moves. It sets `61.next = null` and 74 is gone.

### Remove 35

head holds 22 and not 35, so this is not the front case. The walker starts on 22 and the next value is already 35. It stops after 0 moves.

Then `walker.next = walker.next.next` makes 22 point to 99. The final list is **22 → 99 → 61**.

![head and walker are both on 22. 22 now points to 99 and 35 is skipped. 99 points to 61 and then null](images/linked-list-insertion-removal/12-dry-run-final-2a066c0c.png)

*Step 7. 22 skips 35 and the final list is 22, 99, 61.*

Count the pointer changes in the table. No operation changed more than two pointers. All the time went into walking.

## 7. Code Implementation

The `LinkedList` class keeps a `head` pointer and has six methods. `insertFront`, `insertBack` and `insertAtPosition` add a node. `removeFront`, `removeBack` and `removeValue` take one out. `main` runs the seven operations from the dry run and prints the list after each one.

Positions count from 1. `removeValue` returns false when the value is not in the list. In C++ every removed node is freed with `delete`. The destructor frees whatever is left at the end.

C# uses PascalCase names and Python uses snake_case names. In Python the list variable is called `linked` and the print method is `print_list`, because `list` and `print` are built in names there.

**cpp**

```cpp
#include <iostream>
using namespace std;

struct Node {
    int data;
    Node* next;
    Node(int value) : data(value), next(nullptr) {}
};

class LinkedList {
public:
    Node* head = nullptr;

    ~LinkedList() {
        while (head != nullptr) removeFront();
    }

    void insertFront(int value) {
        Node* newNode = new Node(value);
        newNode->next = head;
        head = newNode;
    }

    void insertBack(int value) {
        Node* newNode = new Node(value);
        if (head == nullptr) {
            head = newNode;
            return;
        }
        Node* walker = head;
        while (walker->next != nullptr) walker = walker->next;
        walker->next = newNode;
    }

    void insertAtPosition(int position, int value) {
        if (position <= 1 || head == nullptr) {
            insertFront(value);
            return;
        }
        Node* walker = head;
        for (int step = 1; step < position - 1 && walker->next != nullptr; step++) {
            walker = walker->next;
        }
        Node* newNode = new Node(value);
        newNode->next = walker->next;
        walker->next = newNode;
    }

    void removeFront() {
        if (head == nullptr) return;
        Node* old = head;
        head = head->next;
        delete old;
    }

    void removeBack() {
        if (head == nullptr) return;
        if (head->next == nullptr) {
            delete head;
            head = nullptr;
            return;
        }
        Node* walker = head;
        while (walker->next->next != nullptr) walker = walker->next;
        delete walker->next;
        walker->next = nullptr;
    }

    bool removeValue(int value) {
        if (head == nullptr) return false;
        if (head->data == value) {
            removeFront();
            return true;
        }
        Node* walker = head;
        while (walker->next != nullptr && walker->next->data != value) walker = walker->next;
        if (walker->next == nullptr) return false;
        Node* target = walker->next;
        walker->next = target->next;
        delete target;
        return true;
    }

    void print() {
        for (Node* cur = head; cur != nullptr; cur = cur->next) cout << cur->data << " -> ";
        cout << "null" << endl;
    }
};

int main() {
    LinkedList list;
    list.insertBack(22);
    list.insertBack(35);
    list.insertBack(48);
    list.insertBack(61);
    list.print();
    list.insertAtPosition(3, 99);
    list.print();
    list.removeValue(48);
    list.print();
    list.insertFront(9);
    list.print();
    list.insertBack(74);
    list.print();
    list.removeFront();
    list.print();
    list.removeBack();
    list.print();
    list.removeValue(35);
    list.print();
    return 0;
}
```

**java**

```java
public class Main {
    static class Node {
        int data;
        Node next;

        Node(int value) {
            data = value;
        }
    }

    static class LinkedList {
        Node head;

        void insertFront(int value) {
            Node newNode = new Node(value);
            newNode.next = head;
            head = newNode;
        }

        void insertBack(int value) {
            Node newNode = new Node(value);
            if (head == null) {
                head = newNode;
                return;
            }
            Node walker = head;
            while (walker.next != null) walker = walker.next;
            walker.next = newNode;
        }

        void insertAtPosition(int position, int value) {
            if (position <= 1 || head == null) {
                insertFront(value);
                return;
            }
            Node walker = head;
            for (int step = 1; step < position - 1 && walker.next != null; step++) {
                walker = walker.next;
            }
            Node newNode = new Node(value);
            newNode.next = walker.next;
            walker.next = newNode;
        }

        void removeFront() {
            if (head == null) return;
            head = head.next;
        }

        void removeBack() {
            if (head == null) return;
            if (head.next == null) {
                head = null;
                return;
            }
            Node walker = head;
            while (walker.next.next != null) walker = walker.next;
            walker.next = null;
        }

        boolean removeValue(int value) {
            if (head == null) return false;
            if (head.data == value) {
                removeFront();
                return true;
            }
            Node walker = head;
            while (walker.next != null && walker.next.data != value) walker = walker.next;
            if (walker.next == null) return false;
            walker.next = walker.next.next;
            return true;
        }

        void print() {
            StringBuilder sb = new StringBuilder();
            for (Node cur = head; cur != null; cur = cur.next) sb.append(cur.data).append(" -> ");
            sb.append("null");
            System.out.println(sb);
        }
    }

    public static void main(String[] args) {
        LinkedList list = new LinkedList();
        list.insertBack(22);
        list.insertBack(35);
        list.insertBack(48);
        list.insertBack(61);
        list.print();
        list.insertAtPosition(3, 99);
        list.print();
        list.removeValue(48);
        list.print();
        list.insertFront(9);
        list.print();
        list.insertBack(74);
        list.print();
        list.removeFront();
        list.print();
        list.removeBack();
        list.print();
        list.removeValue(35);
        list.print();
    }
}
```

**python**

```python
class Node:
    def __init__(self, value):
        self.data = value
        self.next = None


class LinkedList:
    def __init__(self):
        self.head = None

    def insert_front(self, value):
        new_node = Node(value)
        new_node.next = self.head
        self.head = new_node

    def insert_back(self, value):
        new_node = Node(value)
        if self.head is None:
            self.head = new_node
            return
        walker = self.head
        while walker.next is not None:
            walker = walker.next
        walker.next = new_node

    def insert_at_position(self, position, value):
        if position <= 1 or self.head is None:
            self.insert_front(value)
            return
        walker = self.head
        step = 1
        while step < position - 1 and walker.next is not None:
            walker = walker.next
            step += 1
        new_node = Node(value)
        new_node.next = walker.next
        walker.next = new_node

    def remove_front(self):
        if self.head is None:
            return
        self.head = self.head.next

    def remove_back(self):
        if self.head is None:
            return
        if self.head.next is None:
            self.head = None
            return
        walker = self.head
        while walker.next.next is not None:
            walker = walker.next
        walker.next = None

    def remove_value(self, value):
        if self.head is None:
            return False
        if self.head.data == value:
            self.remove_front()
            return True
        walker = self.head
        while walker.next is not None and walker.next.data != value:
            walker = walker.next
        if walker.next is None:
            return False
        walker.next = walker.next.next
        return True

    def print_list(self):
        parts = []
        cur = self.head
        while cur is not None:
            parts.append(str(cur.data) + " -> ")
            cur = cur.next
        print("".join(parts) + "null")


if __name__ == "__main__":
    linked = LinkedList()
    linked.insert_back(22)
    linked.insert_back(35)
    linked.insert_back(48)
    linked.insert_back(61)
    linked.print_list()
    linked.insert_at_position(3, 99)
    linked.print_list()
    linked.remove_value(48)
    linked.print_list()
    linked.insert_front(9)
    linked.print_list()
    linked.insert_back(74)
    linked.print_list()
    linked.remove_front()
    linked.print_list()
    linked.remove_back()
    linked.print_list()
    linked.remove_value(35)
    linked.print_list()
```

**csharp**

```csharp
using System;
using System.Text;

class Node
{
    public int Data;
    public Node Next;

    public Node(int value)
    {
        Data = value;
        Next = null;
    }
}

class LinkedList
{
    public Node Head;

    public void InsertFront(int value)
    {
        Node newNode = new Node(value);
        newNode.Next = Head;
        Head = newNode;
    }

    public void InsertBack(int value)
    {
        Node newNode = new Node(value);
        if (Head == null)
        {
            Head = newNode;
            return;
        }
        Node walker = Head;
        while (walker.Next != null) walker = walker.Next;
        walker.Next = newNode;
    }

    public void InsertAtPosition(int position, int value)
    {
        if (position <= 1 || Head == null)
        {
            InsertFront(value);
            return;
        }
        Node walker = Head;
        for (int step = 1; step < position - 1 && walker.Next != null; step++)
        {
            walker = walker.Next;
        }
        Node newNode = new Node(value);
        newNode.Next = walker.Next;
        walker.Next = newNode;
    }

    public void RemoveFront()
    {
        if (Head == null) return;
        Head = Head.Next;
    }

    public void RemoveBack()
    {
        if (Head == null) return;
        if (Head.Next == null)
        {
            Head = null;
            return;
        }
        Node walker = Head;
        while (walker.Next.Next != null) walker = walker.Next;
        walker.Next = null;
    }

    public bool RemoveValue(int value)
    {
        if (Head == null) return false;
        if (Head.Data == value)
        {
            RemoveFront();
            return true;
        }
        Node walker = Head;
        while (walker.Next != null && walker.Next.Data != value) walker = walker.Next;
        if (walker.Next == null) return false;
        walker.Next = walker.Next.Next;
        return true;
    }

    public void Print()
    {
        StringBuilder sb = new StringBuilder();
        for (Node cur = Head; cur != null; cur = cur.Next) sb.Append(cur.Data).Append(" -> ");
        sb.Append("null");
        Console.WriteLine(sb.ToString());
    }
}

class Program
{
    static void Main()
    {
        LinkedList list = new LinkedList();
        list.InsertBack(22);
        list.InsertBack(35);
        list.InsertBack(48);
        list.InsertBack(61);
        list.Print();
        list.InsertAtPosition(3, 99);
        list.Print();
        list.RemoveValue(48);
        list.Print();
        list.InsertFront(9);
        list.Print();
        list.InsertBack(74);
        list.Print();
        list.RemoveFront();
        list.Print();
        list.RemoveBack();
        list.Print();
        list.RemoveValue(35);
        list.Print();
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Node struct {
	data int
	next *Node
}

type LinkedList struct {
	head *Node
}

func (l *LinkedList) insertFront(value int) {
	newNode := &Node{data: value}
	newNode.next = l.head
	l.head = newNode
}

func (l *LinkedList) insertBack(value int) {
	newNode := &Node{data: value}
	if l.head == nil {
		l.head = newNode
		return
	}
	walker := l.head
	for walker.next != nil {
		walker = walker.next
	}
	walker.next = newNode
}

func (l *LinkedList) insertAtPosition(position int, value int) {
	if position <= 1 || l.head == nil {
		l.insertFront(value)
		return
	}
	walker := l.head
	for step := 1; step < position-1 && walker.next != nil; step++ {
		walker = walker.next
	}
	newNode := &Node{data: value}
	newNode.next = walker.next
	walker.next = newNode
}

func (l *LinkedList) removeFront() {
	if l.head == nil {
		return
	}
	l.head = l.head.next
}

func (l *LinkedList) removeBack() {
	if l.head == nil {
		return
	}
	if l.head.next == nil {
		l.head = nil
		return
	}
	walker := l.head
	for walker.next.next != nil {
		walker = walker.next
	}
	walker.next = nil
}

func (l *LinkedList) removeValue(value int) bool {
	if l.head == nil {
		return false
	}
	if l.head.data == value {
		l.removeFront()
		return true
	}
	walker := l.head
	for walker.next != nil && walker.next.data != value {
		walker = walker.next
	}
	if walker.next == nil {
		return false
	}
	walker.next = walker.next.next
	return true
}

func (l *LinkedList) print() {
	var sb strings.Builder
	for cur := l.head; cur != nil; cur = cur.next {
		sb.WriteString(fmt.Sprintf("%d -> ", cur.data))
	}
	sb.WriteString("null")
	fmt.Println(sb.String())
}

func main() {
	list := &LinkedList{}
	list.insertBack(22)
	list.insertBack(35)
	list.insertBack(48)
	list.insertBack(61)
	list.print()
	list.insertAtPosition(3, 99)
	list.print()
	list.removeValue(48)
	list.print()
	list.insertFront(9)
	list.print()
	list.insertBack(74)
	list.print()
	list.removeFront()
	list.print()
	list.removeBack()
	list.print()
	list.removeValue(35)
	list.print()
}
```

- `insertFront` sets `newNode.next = head` before `head = newNode`. That order keeps the old list reachable.
- `insertBack` walks while `walker.next != null`, so the walker stops on the last node. An empty list is handled first by making the new node the head.
- `insertAtPosition` moves the walker position − 2 times. It also stops early at the last node, so a position past the end adds the node at the back.
- `removeBack` walks while `walker.next.next != null` and stops on the second last node. The one node case is handled first because `head.next.next` would crash there.
- `removeValue` checks head first because head has no predecessor. Then it stops on the predecessor and skips the target with `walker.next = walker.next.next`.
- The program prints 8 lines. The first is `22 -> 35 -> 48 -> 61 -> null` and the last is `22 -> 99 -> 61 -> null`. Every line matches the dry run table.

## 8. Time and Space Complexity

Changing pointers is always O(1). The cost of each operation is the walk needed to reach the predecessor.

| Operation | Time | Space | Why |
|---|---|---|---|
| Insert at front | O(1) | O(1) | No walk, two pointer changes |
| Insert at back | O(n) | O(1) | Walk n − 1 steps to the last node |
| Insert at position p | O(p), worst O(n) | O(1) | Walk p − 2 steps to the predecessor |
| Remove from front | O(1) | O(1) | Move head one step |
| Remove from back | O(n) | O(1) | Walk to the second last node |
| Remove a value | O(n) | O(1) | May check every node |
| Array insert or remove at the front | O(n) | O(1) | Every element shifts one place |

Every method uses only a walker and at most one new node, so the extra space is O(1). The list itself takes O(n) space for n nodes.

### Making the Back Faster

If the list also keeps a **tail** pointer to the last node, insert at the back becomes O(1). You link the new node after tail and then move tail to it.

Remove from the back is still O(n) with a tail pointer. Removing the last node needs the second last node, and a singly linked list cannot step backwards. A **doubly linked list** keeps a `prev` pointer in every node. It can remove from the back in O(1).

> **Note:** Insert or remove in the middle is O(1) only once you already hold the predecessor. Finding it is what costs O(n).

## 9. Common Mistakes

These are the bugs beginners hit most often with insertion and removal.

- **Changing the predecessor first.** Writing `walker.next = newNode` before `newNode.next = walker.next` makes the new node point to itself. The rest of the list is lost. Fix: always link the new node to the rest first.
- **Stopping on the target instead of its predecessor.** Once the walker stands on 48 it cannot go back to change 35. Fix: test `walker.next` in the loop condition and not `walker`.
- **Forgetting to update head.** Inserting at the front without `head = newNode` leaves head on the old first node. Removing the first value without moving head does the same. Fix: treat the front as its own case or use a dummy node.
- **Crashing on empty or tiny lists.** `head.next` fails when head is null and `walker.next.next` fails on a one node list. Fix: check these cases before you start walking.
- **Not freeing memory in C++.** Skipping a node in C++ does not free it. Fix: keep the node in a temporary pointer, relink the list and then `delete` it.
- **Off by one on positions.** For position p the walker moves p − 2 times from head, not p − 1. Fix: check by hand that position 3 stops on the second node.

## 10. When To Use It

Look for these signals in the problem statement.

- Items are added or removed at the **front** again and again, as in a stack or a queue.
- You already hold a pointer to a node and need to insert or delete right after it in O(1).
- The question gives you the `head` of a linked list and asks you to add or delete nodes.
- The size changes a lot and you never need `arr[i]` style access by index.

![Decision chart. With many inserts or removes at the front or middle and no need for index access, use a linked list. Otherwise an array is better](images/linked-list-insertion-removal/13-when-to-use-c36faa64.png)

*Pick a linked list when the list changes often and you do not need index access.*

### Classic Problems

- Remove Linked List Elements, LeetCode 203 (remove every node with a given value)
- Delete Node in a Linked List, LeetCode 237 (remove a node when you only hold that node)
- Remove Nth Node From End of List, LeetCode 19 (find the predecessor, then skip)
- Design Linked List, LeetCode 707 (every operation in this doc)
- Merge Two Sorted Lists, LeetCode 21 (relink nodes in sorted order)

## 11. Key Takeaways

- Insertion and removal in a linked list only change pointers. No element is ever shifted as in an array.
- Insert with two changes in this order: `newNode.next = walker.next` and then `walker.next = newNode`. The other order loses the rest of the list.
- Remove by skipping with `walker.next = walker.next.next`. Remove the first node with `head = head.next`.
- The walker must stop on the predecessor because a singly linked list cannot step backwards.
- Front operations are O(1). Back, position and value operations cost O(n) for the walk. The pointer change itself is always O(1).
- Handle the empty list and the head case first, or add a dummy node so every node has a predecessor.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Remove Nth Node From End of List](https://leetcode.com/problems/remove-nth-node-from-end-of-list/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/remove-nth-node-from-end-of-list.md) |
| 2 | [Remove Duplicates from Sorted List II](https://leetcode.com/problems/remove-duplicates-from-sorted-list-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/remove-duplicates-from-sorted-list-ii.md) |
| 3 | [Swap Nodes in Pairs](https://leetcode.com/problems/swap-nodes-in-pairs/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/swap-nodes-in-pairs.md) |
