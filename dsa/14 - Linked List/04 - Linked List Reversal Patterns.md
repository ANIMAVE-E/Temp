# Linked List Reversal Patterns

*Linked List › Reversal Patterns*

Source: https://algorithmxlr8.io/dsa-topic/linked-list-reversal-patterns

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/linked-list-reversal-patterns-13a0e826e36f413256ba.mp4)

[![Video lesson](images/linked-list-reversal-patterns/video-poster.webp)](https://media.algorithmxlr8.io/dsa/linked-list-reversal-patterns-13a0e826e36f413256ba.mp4)

## Introduction

**Reversing a linked list** means turning every arrow around. The list 1 → 2 → 3 → 4 → 5 becomes 5 → 4 → 3 → 2 → 1, and we do it by changing the links between the nodes.

Think of a line of people where each person keeps a hand on the shoulder of the person in front. To turn the line around you do not ask people to swap places. Each person just moves their hand to the person behind them.

Reversal is one of the most asked linked list questions in interviews. It also hides inside harder problems such as checking a palindrome list or reversing nodes in groups of k. It tests one skill above all: changing pointers without losing any part of the list.

By the end of this doc you will be able to reverse a whole list or any part of it in O(n) time with O(1) extra space.

![The list 1, 2, 3, 4, 5 with head at 1, and below it the reversed list 5, 4, 3, 2, 1 with head at 5. Both end in null](images/linked-list-reversal-patterns/01-overview-d8ba91c1.png)

*Reversal turns every arrow around and node 5 becomes the new head.*

## 1. The Problem It Solves

A **singly linked list** is a chain of nodes. Each node stores a value `val` and a pointer `next` to the node after it. The last node points to **null**, which means nothing. The pointer to the first node is called `head`.

Here is the problem we will use through the whole doc. Given the list 1 → 2 → 3 → 4 → 5 → null, change it so it reads 5 → 4 → 3 → 2 → 1 → null and return the new head.

### The Naive Way

The first idea is to leave the links alone and move the values. Walk the list once and copy the values into an array: [1, 2, 3, 4, 5]. Walk it again and write them back from the end of the array.

| Node position | Old value | Value written back |
|---|---|---|
| 1st | 1 | 5 |
| 2nd | 2 | 4 |
| 3rd | 3 | 3 |
| 4th | 4 | 2 |
| 5th | 5 | 1 |

The list now prints 5, 4, 3, 2, 1. It takes O(n) time but it also needs an array of n values. That is **O(n) extra space**.

Swapping values in place without an array is worse. A singly linked list cannot walk backwards. To reach the last value, then the second last and so on, you must walk from the head every time. That costs O(n²) time.

### Why Moving Values Is Not Enough

- It uses O(n) extra memory, and interviewers ask for O(1).
- The nodes stay where they were. If other code holds a pointer to the node with 5, that node now holds 1.
- Some problems forbid it. Reverse Nodes in k Group says you may not change the values. Only the links may change.

So we want to flip the `next` pointers themselves. That brings a new danger.

### The Danger of Flipping Directly

Say we make node 1 point to null straight away, so the list reads 1 → null. The link from 1 to 2 is gone. Nodes 2, 3, 4 and 5 still sit in memory, but no pointer leads to them any more.

![head still reaches node 1 which points to null. Nodes 2, 3, 4 and 5 are shown in red because nothing points to them](images/linked-list-reversal-patterns/02-lost-link-f1baa665.png)

*Flip the first arrow too early and the rest of the list is lost.*

A node that no pointer reaches is lost for good. So the real problem is this: flip every arrow without ever losing the part of the list that comes after it.

## 2. The Core Idea

Before you change `curr.next`, store it in another pointer called `next`. Now the rest of the list is safe. You can point the current node backwards and still know where to go after that.

Here `curr` is the node we are working on right now. `prev` is the node just behind it, the one it should point to after the flip. At the start nothing is behind node 1, so `prev` is null.

![curr is node 1 and now points left to prev, which is null. The saved pointer next holds node 2 so 2, 3, 4, 5 stay reachable](images/linked-list-reversal-patterns/03-save-then-flip-5fb2decb.png)

*next keeps 2, 3, 4, 5 reachable while node 1 is flipped.*

> 💡 **Save, flip, move.** Save `next = curr.next`, flip `curr.next = prev`, then move `prev` and `curr` one node forward.

Why does this always work? At any moment the list is split into two parts. The left part is already reversed and starts at `prev`. The right part is still in the old order and starts at `curr`.

Each round moves exactly one node from the right part to the front of the left part. When the right part is empty, the left part is the whole list in reverse order and `prev` is its head.

## 3. The Three Pointers

The loop uses three pointers. Each one has one job.

| Pointer | Starts at | Job |
|---|---|---|
| `prev` | null | Head of the part that is already reversed |
| `curr` | `head`, node 1 | The node being flipped in this round |
| `next` | set inside the loop | Saves `curr.next` so the rest is not lost |

![Start state. prev is null on the left. curr is node 1 at the front of 1, 2, 3, 4, 5, null](images/linked-list-reversal-patterns/04-start-047737e8.png)

*At the start nothing is reversed yet and curr is the head.*

Why does `prev` start as null? Node 1 will end up as the last node of the reversed list. The last node must point to null. In the first round node 1 gets `curr.next = prev`, so `prev` must be null at that moment.

### One Round of the Loop

- **Save**: `next = curr.next`. Remember the rest of the list.
- **Flip**: `curr.next = prev`. Point the current node backwards.
- **Move prev**: `prev = curr`. The current node joins the reversed part.
- **Move curr**: `curr = next`. Go to the node we saved.

The loop runs while `curr` is not null. When it stops, `prev` points to the old last node. That node is the new head, so we return `prev`.

> **Note:** The order of the four lines matters. If you flip before you save, `curr.next` already points backwards and the rest of the list is gone.

## 4. Step by Step Example

Let us reverse 1 → 2 → 3 → 4 → 5 → null by hand. We start with `prev = null` and `curr = 1`.

### Flip Node 1

Save `next = 2`. Flip node 1 so it points to `prev`, which is null. Move `prev` to 1 and `curr` to 2.

![Reversed part is 1 pointing to null with prev at 1. Rest of the list is 2, 3, 4, 5, null with curr at 2](images/linked-list-reversal-patterns/05-step-1-962ebe56.png)

*After round 1 the reversed part is 1 → null.*

### Flip Node 2

Save `next = 3`. Flip node 2 so it points to 1. Move `prev` to 2 and `curr` to 3.

![Reversed part is 2, 1, null with prev at 2. Rest of the list is 3, 4, 5, null with curr at 3](images/linked-list-reversal-patterns/06-step-2-ef867ba7.png)

*After round 2 the reversed part is 2 → 1 → null.*

### Flip Node 3

Save `next = 4`. Flip node 3 so it points to 2. Move `prev` to 3 and `curr` to 4.

![Reversed part is 3, 2, 1, null with prev at 3. Rest of the list is 4, 5, null with curr at 4](images/linked-list-reversal-patterns/07-step-3-5643f0da.png)

*After round 3 the reversed part is 3 → 2 → 1 → null.*

### Flip Node 4

Save `next = 5`. Flip node 4 so it points to 3. Move `prev` to 4 and `curr` to 5.

![Reversed part is 4, 3, 2, 1, null with prev at 4. Rest of the list is 5, null with curr at 5](images/linked-list-reversal-patterns/08-step-4-20a96a36.png)

*After round 4 only node 5 is left.*

### Flip Node 5

Save `next = null`, because node 5 was the last node. Flip node 5 so it points to 4. Move `prev` to 5 and `curr` to null.

![The reversed list 5, 4, 3, 2, 1, null with head equal to prev at node 5. curr is null](images/linked-list-reversal-patterns/09-step-5-8c3401c2.png)

*curr is null, so the loop stops and prev is the new head.*

### Stop and Return

Now `curr` is null, so the loop ends. `prev` points to node 5, and we return it as the new head.

| Round | curr | next saved | Flip | prev after | curr after |
|---|---|---|---|---|---|
| 1 | 1 | 2 | 1 → null | 1 | 2 |
| 2 | 2 | 3 | 2 → 1 | 2 | 3 |
| 3 | 3 | 4 | 3 → 2 | 3 | 4 |
| 4 | 4 | 5 | 4 → 3 | 4 | 5 |
| 5 | 5 | null | 5 → 4 | 5 | null |

The result is **5 → 4 → 3 → 2 → 1 → null**. There were 5 nodes and the loop ran 5 times. Each node was flipped exactly once.

## 5. Recursive Reversal

The same reversal can be written with **recursion**, which means a function that calls itself on a smaller input. The idea is simple. Reverse everything after the head first, then fix the head.

- **Base case**: if the list is empty or has one node, it is already reversed. Return it.
- **Recursive step**: call the function on `head.next`. It returns `newHead`, the head of the reversed rest.
- **Fix the head**: `head.next.next = head` makes the node after head point back to it. Then `head.next = null` cuts the old forward link.

For our list the calls go down from 1 to 5. The call on node 5 hits the base case and returns 5. Every call then does its fix on the way back up and passes the same `newHead` along.

| Call | Fix on the way back | Reversed so far |
|---|---|---|
| reverse(5) | base case, return 5 | 5 → null |
| reverse(4) | 5.next = 4, 4.next = null | 5 → 4 → null |
| reverse(3) | 4.next = 3, 3.next = null | 5 → 4 → 3 → null |
| reverse(2) | 3.next = 2, 2.next = null | 5 → 4 → 3 → 2 → null |
| reverse(1) | 2.next = 1, 1.next = null | 5 → 4 → 3 → 2 → 1 → null |

![State after reverse(3) returns. 1 points to 2 and 2 points to 3. newHead 5 points to 4 and 4 points to 3. Node 3 points to null](images/linked-list-reversal-patterns/10-recursive-unwind-500a8b20.png)

*After reverse(3) node 3 is fixed. Nodes 1 and 2 still wait for their turn.*

Look at node 3 in the picture. Node 2 still points to it, because node 2 has not been fixed yet. The call on node 2 will make node 3 point back to node 2.

> **Note:** Every call waits on the **call stack** until the deeper call returns. So the recursive version uses O(n) extra space. A list of a million nodes can overflow the stack, and that is why the loop is preferred.

## 6. Reversing Part of a List

A common pattern reverses only the nodes from position `left` to position `right`. Positions count from 1. With `left = 2` and `right = 4` the list 1 → 2 → 3 → 4 → 5 becomes 1 → 4 → 3 → 2 → 5.

We reuse the same three pointer loop. The only new work is to find where the part starts and to join it back at the end.

### Find the Node Before the Part

Put a **dummy node** in front of the head. A dummy is an extra node whose only job is to sit before the real list. It means even `left = 1` has a node before it.

Call the node just before the part `before`. Start at the dummy and move `left − 1` times. For `left = 2` we move once and stop at node 1.

![dummy, then before at node 1, then the part 2, 3, 4 in blue with curr at 2, then 5 and null](images/linked-list-reversal-patterns/11-sublist-start-bf12cde6.png)

*before stops at node 1 and the part to reverse is 2, 3, 4.*

### Reverse the Part

Set `prev = null` and `curr = before.next`, which is node 2. Run the save, flip, move loop `right − left + 1` times. That is 4 − 2 + 1 = 3 times.

After 3 rounds `prev` is node 4, the new front of the part. `curr` is node 5, the first node after the part. Node 1 still points to node 2, which now points to null.

![dummy points to before at node 1, which still points to 2. prev at 4 points to 3, 3 points to 2 and 2 points to null. curr at 5 points to null](images/linked-list-reversal-patterns/12-sublist-reversed-ce1a5b06.png)

*The part is reversed but not joined yet: 2 points to null.*

### Join the Part Back

- `before.next.next = curr`. Here `before.next` is still node 2, the new tail of the part. Now 2 → 5.
- `before.next = prev`. Now node 1 points to node 4, the new front of the part.

![dummy, 1, then the reversed part 4, 3, 2 in red, then 5 and null](images/linked-list-reversal-patterns/13-sublist-done-19eb7394.png)

*Joined back: 1 → 4 → 3 → 2 → 5 → null.*

Return `dummy.next`, which is node 1. The answer is **1 → 4 → 3 → 2 → 5 → null**.

> 💡 To reverse a part of a list, stop at the node before it. Reverse `right − left + 1` nodes with the same loop. Then join both ends.

Reversing nodes in groups of k uses the same steps. You repeat them for every group of k nodes.

## 7. Code Implementation

`reverseList` reverses the whole list with the loop and returns the new head. `reverseListRecursive` does the same with recursion. `reverseBetween` reverses only positions `left` to `right`. The `main` function builds 1 → 2 → 3 → 4 → 5 and runs all three on the same list, printing it after each one.

C# uses PascalCase names such as `ReverseList` and the fields `Val` and `Next`. Python uses snake_case names and calls the saved pointer `next_node`, because `next` is a built in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

struct Node {
    int val;
    Node* next;
    Node(int v) : val(v), next(nullptr) {}
};

Node* buildList(const vector<int>& values) {
    Node dummy(0);
    Node* tail = &dummy;
    for (int v : values) {
        tail->next = new Node(v);
        tail = tail->next;
    }
    return dummy.next;
}

void printList(Node* head) {
    for (Node* curr = head; curr != nullptr; curr = curr->next) {
        cout << curr->val << " -> ";
    }
    cout << "null" << endl;
}

Node* reverseList(Node* head) {
    Node* prev = nullptr;
    Node* curr = head;
    while (curr != nullptr) {
        Node* next = curr->next;
        curr->next = prev;
        prev = curr;
        curr = next;
    }
    return prev;
}

Node* reverseListRecursive(Node* head) {
    if (head == nullptr || head->next == nullptr) {
        return head;
    }
    Node* newHead = reverseListRecursive(head->next);
    head->next->next = head;
    head->next = nullptr;
    return newHead;
}

Node* reverseBetween(Node* head, int left, int right) {
    Node dummy(0);
    dummy.next = head;
    Node* before = &dummy;
    for (int i = 1; i < left; i++) {
        before = before->next;
    }
    Node* prev = nullptr;
    Node* curr = before->next;
    for (int i = 0; i < right - left + 1; i++) {
        Node* next = curr->next;
        curr->next = prev;
        prev = curr;
        curr = next;
    }
    before->next->next = curr;
    before->next = prev;
    return dummy.next;
}

int main() {
    Node* head = buildList({1, 2, 3, 4, 5});
    printList(head);
    head = reverseList(head);
    printList(head);
    head = reverseListRecursive(head);
    printList(head);
    head = reverseBetween(head, 2, 4);
    printList(head);
    return 0;
}

```

**java**

```java
public class Main {
    static class Node {
        int val;
        Node next;

        Node(int v) {
            val = v;
        }
    }

    static Node buildList(int[] values) {
        Node dummy = new Node(0);
        Node tail = dummy;
        for (int v : values) {
            tail.next = new Node(v);
            tail = tail.next;
        }
        return dummy.next;
    }

    static void printList(Node head) {
        StringBuilder sb = new StringBuilder();
        for (Node curr = head; curr != null; curr = curr.next) {
            sb.append(curr.val).append(" -> ");
        }
        sb.append("null");
        System.out.println(sb);
    }

    static Node reverseList(Node head) {
        Node prev = null;
        Node curr = head;
        while (curr != null) {
            Node next = curr.next;
            curr.next = prev;
            prev = curr;
            curr = next;
        }
        return prev;
    }

    static Node reverseListRecursive(Node head) {
        if (head == null || head.next == null) {
            return head;
        }
        Node newHead = reverseListRecursive(head.next);
        head.next.next = head;
        head.next = null;
        return newHead;
    }

    static Node reverseBetween(Node head, int left, int right) {
        Node dummy = new Node(0);
        dummy.next = head;
        Node before = dummy;
        for (int i = 1; i < left; i++) {
            before = before.next;
        }
        Node prev = null;
        Node curr = before.next;
        for (int i = 0; i < right - left + 1; i++) {
            Node next = curr.next;
            curr.next = prev;
            prev = curr;
            curr = next;
        }
        before.next.next = curr;
        before.next = prev;
        return dummy.next;
    }

    public static void main(String[] args) {
        Node head = buildList(new int[]{1, 2, 3, 4, 5});
        printList(head);
        head = reverseList(head);
        printList(head);
        head = reverseListRecursive(head);
        printList(head);
        head = reverseBetween(head, 2, 4);
        printList(head);
    }
}

```

**python**

```python
class Node:
    def __init__(self, val):
        self.val = val
        self.next = None


def build_list(values):
    dummy = Node(0)
    tail = dummy
    for v in values:
        tail.next = Node(v)
        tail = tail.next
    return dummy.next


def print_list(head):
    parts = []
    curr = head
    while curr is not None:
        parts.append(str(curr.val))
        curr = curr.next
    parts.append("null")
    print(" -> ".join(parts))


def reverse_list(head):
    prev = None
    curr = head
    while curr is not None:
        next_node = curr.next
        curr.next = prev
        prev = curr
        curr = next_node
    return prev


def reverse_list_recursive(head):
    if head is None or head.next is None:
        return head
    new_head = reverse_list_recursive(head.next)
    head.next.next = head
    head.next = None
    return new_head


def reverse_between(head, left, right):
    dummy = Node(0)
    dummy.next = head
    before = dummy
    for _ in range(left - 1):
        before = before.next
    prev = None
    curr = before.next
    for _ in range(right - left + 1):
        next_node = curr.next
        curr.next = prev
        prev = curr
        curr = next_node
    before.next.next = curr
    before.next = prev
    return dummy.next


if __name__ == "__main__":
    head = build_list([1, 2, 3, 4, 5])
    print_list(head)
    head = reverse_list(head)
    print_list(head)
    head = reverse_list_recursive(head)
    print_list(head)
    head = reverse_between(head, 2, 4)
    print_list(head)

```

**csharp**

```csharp
using System;
using System.Text;

class Node
{
    public int Val;
    public Node Next;

    public Node(int v)
    {
        Val = v;
    }
}

class Program
{
    static Node BuildList(int[] values)
    {
        Node dummy = new Node(0);
        Node tail = dummy;
        foreach (int v in values)
        {
            tail.Next = new Node(v);
            tail = tail.Next;
        }
        return dummy.Next;
    }

    static void PrintList(Node head)
    {
        StringBuilder sb = new StringBuilder();
        for (Node curr = head; curr != null; curr = curr.Next)
        {
            sb.Append(curr.Val).Append(" -> ");
        }
        sb.Append("null");
        Console.WriteLine(sb.ToString());
    }

    static Node ReverseList(Node head)
    {
        Node prev = null;
        Node curr = head;
        while (curr != null)
        {
            Node next = curr.Next;
            curr.Next = prev;
            prev = curr;
            curr = next;
        }
        return prev;
    }

    static Node ReverseListRecursive(Node head)
    {
        if (head == null || head.Next == null)
        {
            return head;
        }
        Node newHead = ReverseListRecursive(head.Next);
        head.Next.Next = head;
        head.Next = null;
        return newHead;
    }

    static Node ReverseBetween(Node head, int left, int right)
    {
        Node dummy = new Node(0);
        dummy.Next = head;
        Node before = dummy;
        for (int i = 1; i < left; i++)
        {
            before = before.Next;
        }
        Node prev = null;
        Node curr = before.Next;
        for (int i = 0; i < right - left + 1; i++)
        {
            Node next = curr.Next;
            curr.Next = prev;
            prev = curr;
            curr = next;
        }
        before.Next.Next = curr;
        before.Next = prev;
        return dummy.Next;
    }

    static void Main()
    {
        Node head = BuildList(new int[] { 1, 2, 3, 4, 5 });
        PrintList(head);
        head = ReverseList(head);
        PrintList(head);
        head = ReverseListRecursive(head);
        PrintList(head);
        head = ReverseBetween(head, 2, 4);
        PrintList(head);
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

func buildList(values []int) *Node {
	dummy := &Node{}
	tail := dummy
	for _, v := range values {
		tail.next = &Node{val: v}
		tail = tail.next
	}
	return dummy.next
}

func printList(head *Node) {
	for curr := head; curr != nil; curr = curr.next {
		fmt.Print(curr.val, " -> ")
	}
	fmt.Println("null")
}

func reverseList(head *Node) *Node {
	var prev *Node
	curr := head
	for curr != nil {
		next := curr.next
		curr.next = prev
		prev = curr
		curr = next
	}
	return prev
}

func reverseListRecursive(head *Node) *Node {
	if head == nil || head.next == nil {
		return head
	}
	newHead := reverseListRecursive(head.next)
	head.next.next = head
	head.next = nil
	return newHead
}

func reverseBetween(head *Node, left int, right int) *Node {
	dummy := &Node{next: head}
	before := dummy
	for i := 1; i < left; i++ {
		before = before.next
	}
	var prev *Node
	curr := before.next
	for i := 0; i < right-left+1; i++ {
		next := curr.next
		curr.next = prev
		prev = curr
		curr = next
	}
	before.next.next = curr
	before.next = prev
	return dummy.next
}

func main() {
	head := buildList([]int{1, 2, 3, 4, 5})
	printList(head)
	head = reverseList(head)
	printList(head)
	head = reverseListRecursive(head)
	printList(head)
	head = reverseBetween(head, 2, 4)
	printList(head)
}

```

- `prev` starts as null and `curr` starts at `head`. The loop runs until `curr` becomes null.
- Inside the loop the four lines save `next`, flip the arrow and then move `prev` and `curr`. Keep this order.
- `reverseList` returns `prev`, not `head`. After the loop `head` is node 1, which is now the last node.
- In `reverseListRecursive` the base case also handles an empty list. `head.next.next = head` turns one arrow and `head.next = null` removes the old one.
- In `reverseBetween` the first loop moves `before` `left − 1` times from the dummy. The second loop is the same reversal loop run `right − left + 1` times. The last two lines join the part back.
- The program prints four lines. First the original list 1 -> 2 -> 3 -> 4 -> 5 -> null. Then the reversed list 5 -> 4 -> 3 -> 2 -> 1 -> null. The recursive call turns it back into 1 -> 2 -> 3 -> 4 -> 5 -> null. Last comes 1 -> 4 -> 3 -> 2 -> 5 -> null from the part reversal. These match the dry runs. `reverseBetween` assumes 1 ≤ left ≤ right ≤ n.

## 8. Time and Space Complexity

Every method touches each node a fixed number of times. The difference is in the extra memory.

| Approach | Time | Space | Why |
|---|---|---|---|
| Copy values to an array | O(n) | O(n) | Two passes plus an array of n values |
| Swap values in place | O(n²) | O(1) | Walk from head to reach each value from the end |
| Iterative reversal | O(n) | O(1) | One pass, three pointers |
| Recursive reversal | O(n) | O(n) | n calls wait on the call stack |
| Reverse a part | O(n) | O(1) | Walk to `before`, then flip the part once |

The iterative loop runs once per node and each round does four pointer assignments. So it is O(n) time. It only keeps `prev`, `curr` and `next`, so it uses O(1) extra space. No new node is created.

The recursive version also does O(n) work. But it makes one call per node, and all n calls are on the stack at the deepest point. That is O(n) space.

Reversing a part walks at most `right` nodes in total, which is O(n) in the worst case. The dummy node is one extra node, so space stays O(1).

## 9. Common Mistakes

These are the bugs beginners hit most often when reversing a list.

- **Flipping before saving.** Writing `curr.next = prev` first loses the rest of the list. Fix: always save `next = curr.next` as the first line.
- **Returning the old head.** After the loop `head` is node 1, which now points to null, so the list looks like it has one node. Fix: return `prev`, or set `head = prev`.
- **Starting prev at head.** If `prev` does not start as null, node 1 points back at a real node and the list has a cycle or a wrong tail. Fix: start with `prev = null`.
- **Wrong loop condition.** Using `while (curr.next != null)` stops one node early, so the last node is never flipped. Fix: loop while `curr != null`.
- **Forgetting head.next = null in recursion.** Without it nodes 1 and 2 point at each other and form a cycle. Fix: cut the old link after `head.next.next = head`.
- **Losing the join in a part reversal.** Forgetting `before.next.next = curr` leaves the reversed part ending in null and cuts off 5. Fix: join both ends, and use a dummy node so `left = 1` also works.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks to **reverse** a linked list, the whole list or a part of it.
- It needs to read a singly linked list **from the end**, for example to compare the first half with the second half.
- It asks you to **rearrange** nodes, such as reordering 1, 2, 3, 4, 5 into 1, 5, 2, 4, 3.
- It wants the change done **in place** with O(1) extra space, so a stack or array is not allowed.

### Classic Problems

- Reverse Linked List, LeetCode 206 (the full reversal above)
- Reverse Linked List II, LeetCode 92 (reverse positions left to right)
- Palindrome Linked List, LeetCode 234 (reverse the second half and compare)
- Reorder List, LeetCode 143 (find the middle, reverse the second half, then merge)
- Reverse Nodes in k Group, LeetCode 25 (repeat the part reversal for each group)

## 11. Key Takeaways

- Reversing a linked list means flipping every `next` pointer, not moving the values.
- Use three pointers: `prev` starts as null, `curr` starts at head and `next` saves the rest of the list.
- Each round is save, flip, move. Saving first is what keeps the rest of the list reachable.
- When `curr` becomes null, `prev` is the new head. Return `prev`.
- The loop runs in O(n) time with O(1) space. The recursive version is also O(n) time but uses O(n) stack space.
- To reverse a part, stop at the node before it, reverse `right − left + 1` nodes and join both ends. A dummy node handles `left = 1`.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/reverse-linked-list.md) |
| 2 | [Reverse Linked List II](https://leetcode.com/problems/reverse-linked-list-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/reverse-linked-list-ii.md) |
| 3 | [Reverse Nodes in k-Group](https://leetcode.com/problems/reverse-nodes-in-k-group/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/reverse-nodes-in-k-group.md) |
| 4 | [Reverse Linked List (In-Place Reversal)](https://leetcode.com/problems/reverse-linked-list/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/reverse-linked-list.md) |
