# Introduction to Basic Linked List Operations

*Linked List › Basic Operations*

Source: https://algorithmxlr8.io/dsa-topic/linked-list-basic-operations

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/linked-list-basic-operations-422c563cd3e6503aca8f.mp4)

[![Video lesson](images/linked-list-basic-operations/video-poster.webp)](https://media.algorithmxlr8.io/dsa/linked-list-basic-operations-422c563cd3e6503aca8f.mp4)

## Introduction

A **linked list** is a chain of **nodes**. Each node holds a value called `data` and a link called `next` that points to the node after it. The first node is called the **head**.

The last node points to **null**. Null means there is no node after it, so the chain ends there.

Think of a treasure hunt. Each clue tells you where the next clue is hidden. You cannot jump straight to the fifth clue. You start at the first one and follow the trail. To add a new clue you only change what one or two clues say.

Every linked list question in an interview is built from four basic operations: traversal, search, insertion and deletion. Reversing a list or merging two lists only reuses these same moves.

By the end of this doc you will be able to write all four operations yourself and say what each one costs.

![The list 88, 92, 75 with the four basic operations below it: traverse, search, insert and delete](images/linked-list-basic-operations/01-overview-d0be1726.png)

*Four operations work on the same list 88 → 92 → 75 → null.*

## 1. The Problem It Solves

Say we keep the marks 88, 92 and 75 in this order. New marks keep arriving. Sometimes one must go at the front and sometimes one must be removed from the middle.

### The Naive Way

The first idea is an array. To put 50 at the front of `[88, 92, 75]`, every value must first move one place to the right to make room.

![Array after inserting 50 at index 0, with 88, 92 and 75 each moved one place right](images/linked-list-basic-operations/02-array-shift-b18f2dc7.png)

*To insert 50 at the front, all three old values had to move.*

Three values moved to insert just one. With n values that is n moves, so inserting or deleting at the front of an array costs **O(n)**.

### Why the Naive Way Is Slow

An array keeps its values side by side in memory. A new slot at the front breaks that row, so every value after it has to shift. For 100,000 marks one insert at the front moves 100,000 values.

A linked list does not need its nodes side by side. Each node only knows where the next one is. So the real question is how to read and change a list when all we hold is the head.

## 2. The Core Idea

In a linked list the order lives in the `next` links and not in memory positions. To change the order you only change links. No value ever moves.

We move through the list with a **pointer**. It is just a variable that refers to one node, and we call ours `ptr`. Moving it one step forward means `ptr = ptr.next`.

Every operation has the same two parts. First walk `ptr` from the head to the right node. Then change one or two `next` links.

Here is the idea on a small part of a list. To put 99 between 88 and 92, `ptr` stops on 88. The new node first points to 92. Then 88 points to the new node.

![Node 88 marked ptr now points to new node 99, which points to 92; the old link from 88 to 92 is cut](images/linked-list-basic-operations/03-core-rewire-183f853d.png)

*Two link changes put 99 between 88 and 92.*

> 💡 **Walk to the node before the change, then rewire its next link.** The walk costs O(n) and the rewiring costs O(1).

Why does this work? A list is only what you can reach by following `next` from the head. Once 88 points to 99 and 99 points to 92, a walk from the head meets 99 right between them. No other node needs to know.

The order of the two changes matters. If 88 pointed to 99 first, the only link to 92 would be gone and the rest of the list would be lost. So always connect the new node to the rest of the list first.

## 3. Traversal

**Traversal** means visiting every node once, from the head to the end. Printing a list, counting its nodes and searching it are all traversals.

Start with `ptr` on the head. Use the node, for example print its `data`. Then move with `ptr = ptr.next`. Stop when `ptr` becomes null.

![List 88, 92, 75 where 88 is grey as visited and ptr stands on 92](images/linked-list-basic-operations/04-traverse-62334da1.png)

*ptr has visited 88 and now stands on 92.*

| Step | ptr on | Prints | ptr moves to |
|---|---|---|---|
| 1 | 88 | 88 | 92 |
| 2 | 92 | 92 | 75 |
| 3 | 75 | 75 | null |
| 4 | null | nothing, stop | none |

The list 88 → 92 → 75 prints 88, 92 and 75. Each node is visited exactly once, so traversal takes **O(n)** time.

> **Note:** Always walk with a separate pointer like `ptr`. If you move `head` itself, the start of the list is lost for good.

## 4. Search

**Search** means finding a value. A linked list has no index, so we cannot jump to the middle. We walk from the head and compare each node with the `target`.

We also count the **position** as we go. Positions start at 0 for the head, just like array indices.

![List 88, 92, 75 where 88 and 92 are grey because they are not 75 and the node 75 is red as found](images/linked-list-basic-operations/05-search-ddda2560.png)

*88 and 92 fail the check and 75 is found.*

Search for 75 in 88 → 92 → 75. The head 88 is not 75, so move on. 92 is not 75 either. The next node holds 75, so we return position **2**.

### When the Value Is Missing

Now search for 40 in the same list. All three nodes fail the check and `ptr` becomes null. Reaching null means the value is not in the list, so we return **-1**.

In the worst case the value is at the end or missing. Then we check all n nodes, so search takes **O(n)** time.

## 5. Insertion

Inserting means adding a new node. Nothing shifts. We create the node and change a few links. In the code the new node is called `fresh`.

There are three places to insert. They differ only in how far we must walk first.

| Where | Walk first | Links changed | Time |
|---|---|---|---|
| At the head | none | 2 | O(1) |
| At the tail | to the last node | 1 | O(n) |
| At a position | to the node before it | 2 | O(n) |

### Insert at the Head

Insert 50 at the front of 88 → 92 → 75. First make `fresh.next` point to the current head 88. Then move `head` to `fresh`.

![head now points to the new node 50, which points to 88, then 92, then 75, then null](images/linked-list-basic-operations/06-insert-head-2c62f96d.png)

*50 becomes the new head.*

The list is now 50 → 88 → 92 → 75. No walking was needed, so this takes **O(1)** time. It also works on an empty list, because `fresh.next` simply becomes null.

### Insert at the Tail

The **tail** is the last node, the one whose `next` is null. Insert 60 at the end of 88 → 92 → 75.

Walk `ptr` while `ptr.next` is not null. It stops on 75. Then set `ptr.next = fresh`.

![List 88, 92, 75 with ptr on 75, which now points to the new node 60, then null](images/linked-list-basic-operations/07-insert-tail-db556bfc.png)

*ptr stops on the tail 75 and links it to 60.*

The list is now 88 → 92 → 75 → 60. The walk makes this **O(n)**. If the list is empty there is no tail, so the new node simply becomes the head.

### Insert at a Given Position

Insert 99 at position 1 of 88 → 92 → 75 → 60. Position 1 means 99 should become the second node. So `ptr` must stop on the node before it, which is at position 0.

The loop moves `ptr` exactly `position − 1` times. Here that is 0 times, so `ptr` stays on 88. Now do the two changes from the core idea. `fresh.next = ptr.next` makes 99 point to 92. Then `ptr.next = fresh` makes 88 point to 99.

![Node 88 marked ptr now points to new node 99, which points to 92; the old link from 88 to 92 is cut](images/linked-list-basic-operations/03-core-rewire-183f853d.png)

*99 is linked in between 88 and 92.*

The list is now 88 → 99 → 92 → 75 → 60. Position 0 has no node before it, so we reuse insert at the head. A position bigger than the length makes `ptr` null during the walk, so we report it as invalid.

> **Note:** Valid positions go from 0 up to the length of the list. Inserting at a position equal to the length adds the node at the tail.

## 6. Deletion

Deleting a node means making the list skip it. We change the one link that points to it, so a walk from the head never reaches it again.

Java, Python, C# and Go have a **garbage collector**. It is the part of the language that frees memory nobody uses any more, so the skipped node is cleaned up for you. In C++ you must free it yourself with `delete`, or the memory leaks.

### Delete the Head

Delete the head of 88 → 92 → 75. Just move `head` to `head.next`. Now the list starts at 92.

![head now points to 92; the old head 88 is red as removed](images/linked-list-basic-operations/08-delete-head-dac53757.png)

*head moves one step and 88 is no longer reachable.*

The list is now 92 → 75. This takes **O(1)** time. If the list is empty there is nothing to delete, so check for null first.

### Delete the Tail

Delete the tail of 88 → 92 → 75 → 60. To remove 60 we must change the link of the **second to last** node 75. A singly linked list cannot walk back, so `ptr` must stop one node early.

Walk while `ptr.next.next` is not null. That is the node two steps ahead. On 88 it is 75 and on 92 it is 60, so keep going. On 75 it is null, so stop and set `ptr.next = null`.

![List 88, 92, 75 with ptr on 75 now pointing to null; the link to 60 is cut and 60 is red](images/linked-list-basic-operations/09-delete-tail-284daba7.png)

*75 now points to null and 60 is removed.*

The list is now 88 → 92 → 75. The walk makes this **O(n)**. A list with one node has no second to last node, so there we just set `head` to null.

### Delete a Given Value

Delete 92 from 88 → 92 → 75 → 60. Walk `ptr` until `ptr.next` holds 92. That is true at once, because 88 is followed by 92. Then set `ptr.next = ptr.next.next` so 88 points to 75.

![Node 88 marked ptr points past 92 to 75, then 60, then null; 92 is red as removed](images/linked-list-basic-operations/10-delete-middle-aa0819bc.png)

*88 skips 92 and points straight to 75.*

The list is now 88 → 75 → 60. If the head holds the value, we reuse delete the head. If `ptr.next` becomes null, the value is not in the list and nothing changes.

> 💡 **To delete a node you need the node before it.** That is why the walk looks at `ptr.next` and not at `ptr`.

## 7. Step by Step Example

Now let us run every operation one after another on one list. This is exactly what `main` does in the code below. We start with 88 → 92 → 75.

### Grow the List

Insert 50 at the head. `fresh.next` points to 88 and `head` moves to 50.

Then insert 60 at the tail. `ptr` walks over 50, 88 and 92 and stops on 75, the last node. 75 now points to 60.

![List 50, 88, 92, 75, 60, null with the new nodes 50 and 60 in blue](images/linked-list-basic-operations/11-dry-run-middle-eb62f199.png)

*After both inserts the list is 50 → 88 → 92 → 75 → 60.*

### Search Two Values

Search 75. It checks 50 at position 0, 88 at position 1 and 92 at position 2. It finds 75 at position **3**.

Search 40. All five nodes fail the check. `ptr` reaches null, so the answer is **-1**.

### Remove and Rewire

Delete the head. `head` moves from 50 to 88 and the list is 88 → 92 → 75 → 60.

Insert 99 at position 1. `ptr` stays on 88. 99 points to 92 and then 88 points to 99.

Delete the tail. `ptr` stops on 75 because the node two steps ahead of it is null. 75 now points to null and 60 is gone.

Finally delete 92. On 88 the next node is 99, so `ptr` moves to 99. Now the next node is 92, so 99 is made to point to 75.

![Final list 88, 99, 75, null with 99 in blue](images/linked-list-basic-operations/12-dry-run-final-798654e1.png)

*The final list is 88 → 99 → 75.*

| Step | Operation | Walk | List after | Returns |
|---|---|---|---|---|
| 0 | start | none | 88 → 92 → 75 | none |
| 1 | insertAtHead(50) | none | 50 → 88 → 92 → 75 | none |
| 2 | insertAtTail(60) | ptr stops on 75 | 50 → 88 → 92 → 75 → 60 | none |
| 3 | search(75) | 4 nodes checked | no change | 3 |
| 4 | search(40) | 5 nodes checked | no change | -1 |
| 5 | deleteHead() | none | 88 → 92 → 75 → 60 | true |
| 6 | insertAtPosition(1, 99) | ptr stays on 88 | 88 → 99 → 92 → 75 → 60 | true |
| 7 | deleteTail() | ptr stops on 75 | 88 → 99 → 92 → 75 | true |
| 8 | deleteValue(92) | ptr stops on 99 | 88 → 99 → 75 | true |

The lines printed by the code match the List after column. The final list is **88 → 99 → 75**.

## 8. Code Implementation

The `LinkedList` class keeps one field, `head`. `printList` traverses the list and prints it. `search` returns the position of `target` or -1 when it is missing.

The three insert methods and the three delete methods follow the sections above. `insertAtPosition` and every delete method return false when there is nothing to do. The `main` function runs the dry run and prints the list after each change.

C# uses PascalCase names. Python uses snake_case names and calls the list object `linked`, because `list` is a built in name there. The C++ version frees each removed node with `delete` and frees the rest in its destructor.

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
        while (head != nullptr) {
            deleteHead();
        }
    }

    void printList() {
        Node* ptr = head;
        while (ptr != nullptr) {
            cout << ptr->data << " -> ";
            ptr = ptr->next;
        }
        cout << "null" << endl;
    }

    int search(int target) {
        Node* ptr = head;
        int position = 0;
        while (ptr != nullptr) {
            if (ptr->data == target) {
                return position;
            }
            ptr = ptr->next;
            position++;
        }
        return -1;
    }

    void insertAtHead(int value) {
        Node* fresh = new Node(value);
        fresh->next = head;
        head = fresh;
    }

    void insertAtTail(int value) {
        Node* fresh = new Node(value);
        if (head == nullptr) {
            head = fresh;
            return;
        }
        Node* ptr = head;
        while (ptr->next != nullptr) {
            ptr = ptr->next;
        }
        ptr->next = fresh;
    }

    bool insertAtPosition(int position, int value) {
        if (position < 0) {
            return false;
        }
        if (position == 0) {
            insertAtHead(value);
            return true;
        }
        Node* ptr = head;
        for (int i = 0; i < position - 1 && ptr != nullptr; i++) {
            ptr = ptr->next;
        }
        if (ptr == nullptr) {
            return false;
        }
        Node* fresh = new Node(value);
        fresh->next = ptr->next;
        ptr->next = fresh;
        return true;
    }

    bool deleteHead() {
        if (head == nullptr) {
            return false;
        }
        Node* old = head;
        head = head->next;
        delete old;
        return true;
    }

    bool deleteTail() {
        if (head == nullptr) {
            return false;
        }
        if (head->next == nullptr) {
            delete head;
            head = nullptr;
            return true;
        }
        Node* ptr = head;
        while (ptr->next->next != nullptr) {
            ptr = ptr->next;
        }
        delete ptr->next;
        ptr->next = nullptr;
        return true;
    }

    bool deleteValue(int target) {
        if (head == nullptr) {
            return false;
        }
        if (head->data == target) {
            return deleteHead();
        }
        Node* ptr = head;
        while (ptr->next != nullptr && ptr->next->data != target) {
            ptr = ptr->next;
        }
        if (ptr->next == nullptr) {
            return false;
        }
        Node* old = ptr->next;
        ptr->next = old->next;
        delete old;
        return true;
    }
};

int main() {
    LinkedList list;
    list.insertAtTail(88);
    list.insertAtTail(92);
    list.insertAtTail(75);
    list.printList();
    list.insertAtHead(50);
    list.printList();
    list.insertAtTail(60);
    list.printList();
    cout << "search 75: " << list.search(75) << endl;
    cout << "search 40: " << list.search(40) << endl;
    list.deleteHead();
    list.printList();
    list.insertAtPosition(1, 99);
    list.printList();
    list.deleteTail();
    list.printList();
    list.deleteValue(92);
    list.printList();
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
            next = null;
        }
    }

    static class LinkedList {
        Node head = null;

        void printList() {
            StringBuilder sb = new StringBuilder();
            Node ptr = head;
            while (ptr != null) {
                sb.append(ptr.data).append(" -> ");
                ptr = ptr.next;
            }
            sb.append("null");
            System.out.println(sb);
        }

        int search(int target) {
            Node ptr = head;
            int position = 0;
            while (ptr != null) {
                if (ptr.data == target) {
                    return position;
                }
                ptr = ptr.next;
                position++;
            }
            return -1;
        }

        void insertAtHead(int value) {
            Node fresh = new Node(value);
            fresh.next = head;
            head = fresh;
        }

        void insertAtTail(int value) {
            Node fresh = new Node(value);
            if (head == null) {
                head = fresh;
                return;
            }
            Node ptr = head;
            while (ptr.next != null) {
                ptr = ptr.next;
            }
            ptr.next = fresh;
        }

        boolean insertAtPosition(int position, int value) {
            if (position < 0) {
                return false;
            }
            if (position == 0) {
                insertAtHead(value);
                return true;
            }
            Node ptr = head;
            for (int i = 0; i < position - 1 && ptr != null; i++) {
                ptr = ptr.next;
            }
            if (ptr == null) {
                return false;
            }
            Node fresh = new Node(value);
            fresh.next = ptr.next;
            ptr.next = fresh;
            return true;
        }

        boolean deleteHead() {
            if (head == null) {
                return false;
            }
            head = head.next;
            return true;
        }

        boolean deleteTail() {
            if (head == null) {
                return false;
            }
            if (head.next == null) {
                head = null;
                return true;
            }
            Node ptr = head;
            while (ptr.next.next != null) {
                ptr = ptr.next;
            }
            ptr.next = null;
            return true;
        }

        boolean deleteValue(int target) {
            if (head == null) {
                return false;
            }
            if (head.data == target) {
                return deleteHead();
            }
            Node ptr = head;
            while (ptr.next != null && ptr.next.data != target) {
                ptr = ptr.next;
            }
            if (ptr.next == null) {
                return false;
            }
            ptr.next = ptr.next.next;
            return true;
        }
    }

    public static void main(String[] args) {
        LinkedList list = new LinkedList();
        list.insertAtTail(88);
        list.insertAtTail(92);
        list.insertAtTail(75);
        list.printList();
        list.insertAtHead(50);
        list.printList();
        list.insertAtTail(60);
        list.printList();
        System.out.println("search 75: " + list.search(75));
        System.out.println("search 40: " + list.search(40));
        list.deleteHead();
        list.printList();
        list.insertAtPosition(1, 99);
        list.printList();
        list.deleteTail();
        list.printList();
        list.deleteValue(92);
        list.printList();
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

    def print_list(self):
        parts = []
        ptr = self.head
        while ptr is not None:
            parts.append(str(ptr.data))
            ptr = ptr.next
        parts.append("null")
        print(" -> ".join(parts))

    def search(self, target):
        ptr = self.head
        position = 0
        while ptr is not None:
            if ptr.data == target:
                return position
            ptr = ptr.next
            position += 1
        return -1

    def insert_at_head(self, value):
        fresh = Node(value)
        fresh.next = self.head
        self.head = fresh

    def insert_at_tail(self, value):
        fresh = Node(value)
        if self.head is None:
            self.head = fresh
            return
        ptr = self.head
        while ptr.next is not None:
            ptr = ptr.next
        ptr.next = fresh

    def insert_at_position(self, position, value):
        if position < 0:
            return False
        if position == 0:
            self.insert_at_head(value)
            return True
        ptr = self.head
        i = 0
        while i < position - 1 and ptr is not None:
            ptr = ptr.next
            i += 1
        if ptr is None:
            return False
        fresh = Node(value)
        fresh.next = ptr.next
        ptr.next = fresh
        return True

    def delete_head(self):
        if self.head is None:
            return False
        self.head = self.head.next
        return True

    def delete_tail(self):
        if self.head is None:
            return False
        if self.head.next is None:
            self.head = None
            return True
        ptr = self.head
        while ptr.next.next is not None:
            ptr = ptr.next
        ptr.next = None
        return True

    def delete_value(self, target):
        if self.head is None:
            return False
        if self.head.data == target:
            return self.delete_head()
        ptr = self.head
        while ptr.next is not None and ptr.next.data != target:
            ptr = ptr.next
        if ptr.next is None:
            return False
        ptr.next = ptr.next.next
        return True


if __name__ == "__main__":
    linked = LinkedList()
    linked.insert_at_tail(88)
    linked.insert_at_tail(92)
    linked.insert_at_tail(75)
    linked.print_list()
    linked.insert_at_head(50)
    linked.print_list()
    linked.insert_at_tail(60)
    linked.print_list()
    print("search 75:", linked.search(75))
    print("search 40:", linked.search(40))
    linked.delete_head()
    linked.print_list()
    linked.insert_at_position(1, 99)
    linked.print_list()
    linked.delete_tail()
    linked.print_list()
    linked.delete_value(92)
    linked.print_list()

```

**csharp**

```csharp
using System;
using System.Text;

public class Node
{
    public int Data;
    public Node Next;

    public Node(int value)
    {
        Data = value;
        Next = null;
    }
}

public class LinkedList
{
    public Node Head = null;

    public void PrintList()
    {
        StringBuilder sb = new StringBuilder();
        Node ptr = Head;
        while (ptr != null)
        {
            sb.Append(ptr.Data).Append(" -> ");
            ptr = ptr.Next;
        }
        sb.Append("null");
        Console.WriteLine(sb.ToString());
    }

    public int Search(int target)
    {
        Node ptr = Head;
        int position = 0;
        while (ptr != null)
        {
            if (ptr.Data == target)
            {
                return position;
            }
            ptr = ptr.Next;
            position++;
        }
        return -1;
    }

    public void InsertAtHead(int value)
    {
        Node fresh = new Node(value);
        fresh.Next = Head;
        Head = fresh;
    }

    public void InsertAtTail(int value)
    {
        Node fresh = new Node(value);
        if (Head == null)
        {
            Head = fresh;
            return;
        }
        Node ptr = Head;
        while (ptr.Next != null)
        {
            ptr = ptr.Next;
        }
        ptr.Next = fresh;
    }

    public bool InsertAtPosition(int position, int value)
    {
        if (position < 0)
        {
            return false;
        }
        if (position == 0)
        {
            InsertAtHead(value);
            return true;
        }
        Node ptr = Head;
        for (int i = 0; i < position - 1 && ptr != null; i++)
        {
            ptr = ptr.Next;
        }
        if (ptr == null)
        {
            return false;
        }
        Node fresh = new Node(value);
        fresh.Next = ptr.Next;
        ptr.Next = fresh;
        return true;
    }

    public bool DeleteHead()
    {
        if (Head == null)
        {
            return false;
        }
        Head = Head.Next;
        return true;
    }

    public bool DeleteTail()
    {
        if (Head == null)
        {
            return false;
        }
        if (Head.Next == null)
        {
            Head = null;
            return true;
        }
        Node ptr = Head;
        while (ptr.Next.Next != null)
        {
            ptr = ptr.Next;
        }
        ptr.Next = null;
        return true;
    }

    public bool DeleteValue(int target)
    {
        if (Head == null)
        {
            return false;
        }
        if (Head.Data == target)
        {
            return DeleteHead();
        }
        Node ptr = Head;
        while (ptr.Next != null && ptr.Next.Data != target)
        {
            ptr = ptr.Next;
        }
        if (ptr.Next == null)
        {
            return false;
        }
        ptr.Next = ptr.Next.Next;
        return true;
    }
}

public class Program
{
    static void Main()
    {
        LinkedList list = new LinkedList();
        list.InsertAtTail(88);
        list.InsertAtTail(92);
        list.InsertAtTail(75);
        list.PrintList();
        list.InsertAtHead(50);
        list.PrintList();
        list.InsertAtTail(60);
        list.PrintList();
        Console.WriteLine("search 75: " + list.Search(75));
        Console.WriteLine("search 40: " + list.Search(40));
        list.DeleteHead();
        list.PrintList();
        list.InsertAtPosition(1, 99);
        list.PrintList();
        list.DeleteTail();
        list.PrintList();
        list.DeleteValue(92);
        list.PrintList();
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

func (l *LinkedList) printList() {
	var sb strings.Builder
	ptr := l.head
	for ptr != nil {
		fmt.Fprintf(&sb, "%d -> ", ptr.data)
		ptr = ptr.next
	}
	sb.WriteString("null")
	fmt.Println(sb.String())
}

func (l *LinkedList) search(target int) int {
	ptr := l.head
	position := 0
	for ptr != nil {
		if ptr.data == target {
			return position
		}
		ptr = ptr.next
		position++
	}
	return -1
}

func (l *LinkedList) insertAtHead(value int) {
	fresh := &Node{data: value}
	fresh.next = l.head
	l.head = fresh
}

func (l *LinkedList) insertAtTail(value int) {
	fresh := &Node{data: value}
	if l.head == nil {
		l.head = fresh
		return
	}
	ptr := l.head
	for ptr.next != nil {
		ptr = ptr.next
	}
	ptr.next = fresh
}

func (l *LinkedList) insertAtPosition(position, value int) bool {
	if position < 0 {
		return false
	}
	if position == 0 {
		l.insertAtHead(value)
		return true
	}
	ptr := l.head
	for i := 0; i < position-1 && ptr != nil; i++ {
		ptr = ptr.next
	}
	if ptr == nil {
		return false
	}
	fresh := &Node{data: value}
	fresh.next = ptr.next
	ptr.next = fresh
	return true
}

func (l *LinkedList) deleteHead() bool {
	if l.head == nil {
		return false
	}
	l.head = l.head.next
	return true
}

func (l *LinkedList) deleteTail() bool {
	if l.head == nil {
		return false
	}
	if l.head.next == nil {
		l.head = nil
		return true
	}
	ptr := l.head
	for ptr.next.next != nil {
		ptr = ptr.next
	}
	ptr.next = nil
	return true
}

func (l *LinkedList) deleteValue(target int) bool {
	if l.head == nil {
		return false
	}
	if l.head.data == target {
		return l.deleteHead()
	}
	ptr := l.head
	for ptr.next != nil && ptr.next.data != target {
		ptr = ptr.next
	}
	if ptr.next == nil {
		return false
	}
	ptr.next = ptr.next.next
	return true
}

func main() {
	list := &LinkedList{}
	list.insertAtTail(88)
	list.insertAtTail(92)
	list.insertAtTail(75)
	list.printList()
	list.insertAtHead(50)
	list.printList()
	list.insertAtTail(60)
	list.printList()
	fmt.Println("search 75:", list.search(75))
	fmt.Println("search 40:", list.search(40))
	list.deleteHead()
	list.printList()
	list.insertAtPosition(1, 99)
	list.printList()
	list.deleteTail()
	list.printList()
	list.deleteValue(92)
	list.printList()
}

```

- `printList` is plain traversal. The loop runs while `ptr` is not null and moves with `ptr = ptr.next`.
- `search` keeps `position` in step with `ptr`, so it can say where the value was found.
- `insertAtHead` sets `fresh.next = head` before `head = fresh`. Swapping the two lines would make the new node point to itself.
- `insertAtTail` walks while `ptr.next` is not null. So `ptr` stops on the last node and not on null.
- `insertAtPosition` walks `position − 1` steps and stops early if `ptr` becomes null. A null `ptr` means the position is past the end.
- `deleteTail` handles a one node list on its own. For longer lists it walks while `ptr.next.next` is not null.
- `deleteValue` checks the head first. After that it looks one node ahead with `ptr.next.data`, so `ptr` is always the node before the one to remove.

## 9. Time and Space Complexity

Here n is the number of nodes. Work at the head is O(1). Anything that has to walk is O(n).

| Operation | Time | Space | Why |
|---|---|---|---|
| Traversal | O(n) | O(1) | Visits each node once |
| Search | O(n) | O(1) | May check every node |
| Insert at head | O(1) | O(1) | Two link changes, no walk |
| Insert at tail | O(n) | O(1) | Walks to the last node |
| Insert at position | O(n) | O(1) | Walks to the node before it |
| Delete head | O(1) | O(1) | head moves one step |
| Delete tail | O(n) | O(1) | Walks to the second to last node |
| Delete by value | O(n) | O(1) | Walks to the node before it |

Every operation uses O(1) extra space. We only keep `ptr`, a counter and at most one new node. The list itself takes O(n) space for its n nodes.

Insert at the tail becomes O(1) if you also keep a **tail pointer** that always refers to the last node. Delete at the tail stays O(n) even then, because you still need the node before the tail. A doubly linked list solves that with a `prev` link in each node.

Compare this with an array. Inserting at the front of an array is O(n) because of the shift, while a linked list does it in O(1). Reading the value at index i is O(1) in an array but O(n) in a linked list.

## 10. Common Mistakes

These are the bugs beginners hit most often with linked list operations.

- **Moving `head` while traversing.** The start of the list is lost. Fix: copy it into `ptr` and move `ptr` instead.
- **Rewiring in the wrong order.** Setting `ptr.next = fresh` first cuts off the rest of the list. Fix: set `fresh.next = ptr.next` first.
- **Forgetting the empty list.** Reading `head.next` when `head` is null crashes the program. Fix: check for null at the start of insert at the tail and of every delete.
- **Stopping on the wrong node.** A delete needs the node before the target, but looping while `ptr` is not null goes past it. Fix: loop on `ptr.next`, or on `ptr.next.next` for the tail.
- **Ignoring the one node list.** `ptr.next.next` crashes when the head is the only node. Fix: treat it as its own case and set `head` to null.
- **Not freeing memory in C++.** A skipped node still sits in memory. Fix: keep a pointer to it and call `delete` after the rewiring.

## 11. When To Use It

Look for these signals in the problem statement.

- The input is the `head` of a linked list, or the question talks about nodes and `next` pointers.
- Values are added or removed often at the front or in the middle, and you rarely need the value at a given index.
- You must build a stack or a queue by hand. Both are just inserts and deletes at the ends of a list.
- Items change their order a lot, such as moving a recently used item to the front of a cache.

### Classic Problems

- Design Linked List, LeetCode 707 (every operation in this doc)
- Remove Linked List Elements, LeetCode 203 (delete by value)
- Delete Node in a Linked List, LeetCode 237 (delete when you only hold that node)
- Reverse Linked List, LeetCode 206 (traversal with rewiring)
- Merge Two Sorted Lists, LeetCode 21 (traversal with insert at the tail)

## 12. Key Takeaways

- A linked list is a chain of nodes. You only hold the `head` and you move with `ptr = ptr.next` until null.
- Every operation is a walk to the right node followed by one or two link changes.
- Work at the head is O(1). Search and work at the tail or at a position need a walk, so they are O(n).
- To insert, connect the new node to the rest of the list first. Only then link the node before it to the new node.
- To delete, stop on the node before the target and set its `next` to skip it.
- Always test the empty list, the one node list and position 0.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Design Linked List](https://leetcode.com/problems/design-linked-list/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/design-linked-list.md) |
| 2 | [Add Two Numbers](https://leetcode.com/problems/add-two-numbers/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/add-two-numbers.md) |
| 3 | [Partition List](https://leetcode.com/problems/partition-list/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/partition-list.md) |
| 4 | [Rotate List](https://leetcode.com/problems/rotate-list/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/rotate-list.md) |
