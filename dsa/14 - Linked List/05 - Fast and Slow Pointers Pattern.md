# Fast and Slow Pointers Pattern

*Linked List › Fast and Slow Pointers*

Source: https://algorithmxlr8.io/dsa-topic/linked-list-fast-slow-pointers

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/linked-list-fast-slow-pointers-5a224cc8907095364a0d.mp4)

[![Video lesson](images/linked-list-fast-slow-pointers/video-poster.webp)](https://media.algorithmxlr8.io/dsa/linked-list-fast-slow-pointers-5a224cc8907095364a0d.mp4)

## Introduction

**Fast and slow pointers** is a linked list technique. You walk two pointers through the same list at different speeds. The **slow pointer** moves one node per step and the **fast pointer** moves two nodes per step.

Think of two friends jogging on the same road. One runs twice as fast as the other. When the fast friend reaches the end of the road, the slow friend is exactly halfway. If the road is a circular track instead, the fast friend laps the slow one and they meet.

A linked list does not tell you its length. You can only move forward from the first node. This pattern finds the middle node in one pass. It also tells you if the list loops back on itself and where that loop starts. All of this needs only O(1) extra memory, which is why interviewers ask it so often.

By the end of this doc you will be able to find the middle of a list and detect a cycle and its start with just two pointers.

![List 10, 20, 30, 40, 50 with slow at 30 and fast at 50 just before null](images/linked-list-fast-slow-pointers/01-overview-0baf2abc.png)

*When fast reaches the last node, slow is on the middle node 30.*

## 1. The Problem It Solves

A **linked list** is a chain of **nodes**. Each node stores a value and a `next` pointer to the node after it. The first node is the **head** and the last node points to `null`.

Here is the first problem we will use. Given the list `10 → 20 → 30 → 40 → 50`, return its **middle node**. We are not told the length.

### The Naive Way

First walk the whole list and count the nodes. The count is 5. Then start again from the head and move 5 / 2 = 2 steps using whole number division. You land on 30.

![Pass 1 counts 5 nodes. Pass 2 walks 2 steps from the head and reaches the middle 30](images/linked-list-fast-slow-pointers/02-two-passes-930f8bfe.png)

*The naive way walks the same list twice.*

It works. But we walked the list twice, and the first walk was only for counting.

### The Cycle Problem

The second problem is harder. In some lists the last node points back to an earlier node instead of `null`. This loop is called a **cycle**. A normal loop that walks until `null` would then run forever.

The naive fix is to store every visited node in a hash set. If you reach a node that is already in the set, the list has a cycle. For a list of n nodes this takes O(n) time but also O(n) extra memory.

Fast and slow pointers solve both problems in one pass with O(1) extra memory.

## 2. The Core Idea

Put two pointers on the head. On every step `slow` moves one node and `fast` moves two nodes.

After k steps slow has walked k nodes and fast has walked 2k nodes. Fast is always twice as far from the head as slow.

![After k moves slow has walked k steps and fast has walked 2k steps. When fast is at the end, slow is at half the distance](images/linked-list-fast-slow-pointers/03-core-idea-3dd4d862.png)

*Fast covers twice the distance, so slow is always at the halfway point.*

> 💡 **Slow moves 1 and fast moves 2.** When fast reaches the end, slow is at the middle. If fast ever lands on slow, the list has a cycle.

Why does one speed difference answer two questions? On a straight list fast pulls one node further ahead on every step. It hits the end first, and at that moment slow has covered exactly half of fast's distance.

In a cycle there is no end to hit. Fast goes round the loop and comes up behind slow. It gains one node on every step, so the distance between them shrinks to zero and they meet.

## 3. Finding the Middle

Let us find the middle of `10 → 20 → 30 → 40 → 50`. Both pointers start at 10.

The loop runs only while `fast` can safely take two steps. That means `fast` is not `null` and `fast.next` is not `null`. When this check fails, `slow` is the answer.

### First Move

`slow` moves from 10 to 20. `fast` jumps two nodes from 10 to 30.

![10 is done. slow is at 20 and fast is at 30. 40 and 50 are not reached yet](images/linked-list-fast-slow-pointers/04-middle-move-1-aebe5a12.png)

*Move 1: slow is at 20 and fast is at 30.*

### Second Move

30 has a next node, so we move again. `slow` goes to 30 and `fast` goes from 30 to 50.

![slow is at 30 and fast is at 50, the last node before null](images/linked-list-fast-slow-pointers/05-middle-move-2-6cdfaf8f.png)

*Move 2: fast is on the last node, so slow at 30 is the middle.*

### Fast Reaches the End

Now `fast.next` is `null`. Fast cannot take two more steps, so the loop stops. `slow` is at **30**, the middle node.

| Step | slow | fast | Can fast move twice? |
|---|---|---|---|
| Start | 10 | 10 | yes, 10 → 20 → 30 |
| 1 | 20 | 30 | yes, 30 → 40 → 50 |
| 2 | **30** | 50 | no, 50 has no next node |

We made only 2 moves in a single pass. The naive way needed one full walk to count and a second walk to reach 30.

### Even Length Lists

A list with an even number of nodes has two middle nodes. In `10 → 20 → 30 → 40` they are 20 and 30.

Run the same loop. After move 1 `slow` is at 20 and `fast` is at 30. 30 has a next node, so we move again. `slow` goes to 30 and `fast` jumps past 40 to `null`. The loop stops with `slow` at **30**, the second middle.

![List 10, 20, 30, 40 with slow at 30 and fast at null](images/linked-list-fast-slow-pointers/06-middle-even-7cc27e64.png)

*In an even list this loop stops on the second middle.*

> **Note:** If a problem needs the **first** middle, loop while `fast.next` and `fast.next.next` are not `null`. On 10, 20, 30, 40 that stops with slow at 20.

## 4. Detecting a Cycle

Now the second problem. Here is a list with a cycle. The nodes are A = 10, B = 20, C = 30, D = 40 and E = 50. E does not point to `null`. It points back to C.

![A 10 to B 20 to C 30 to D 40 to E 50, and E points back to C](images/linked-list-fast-slow-pointers/07-cycle-shape-0ebdb093.png)

*E links back to C. So C, D and E form a loop with no end.*

The part before the loop is A and B. The loop itself is C, D and E. So the **cycle length** is 3. C is the **cycle start**, the first node of the loop that you reach from the head.

### Two Ways the Loop Can End

- **No cycle.** Fast runs ahead and reaches `null`. The loop stops and we return false.
- **Cycle.** Fast never finds `null`. It goes round the loop and catches slow from behind. When `slow == fast` we return true.

### Why Fast Cannot Jump Over Slow

Once both pointers are inside the loop, look at the **gap**. The gap is the number of steps fast must walk forward to reach slow.

On each move slow adds 1 step to the gap and fast removes 2 steps from it. So the gap shrinks by exactly 1 per move.

![Fast is d steps behind slow. After one move it is d − 1 steps behind. After d − 1 more moves the gap is 0 and they meet](images/linked-list-fast-slow-pointers/08-gap-shrinks-ced9d302.png)

*The gap drops by one per move, so it reaches 0 and never skips past it.*

A gap that drops by one each time must hit 0. It cannot go from 1 straight to −1. So fast always lands exactly on slow and never hops over it.

> 💡 Fast gains **exactly one node per move** on slow. Inside a loop of length L they meet within L moves after slow enters the loop.

## 5. Step by Step Example

Let us run cycle detection on the list A to E, where E points back to C. Both pointers start at A (10). We compare them only after each move, because at the start they are always equal.

### First Move

`slow` moves to B (20). `fast` moves two nodes from A to C (30). They are on different nodes.

![A is done. slow is at B 20 and fast is at C 30](images/linked-list-fast-slow-pointers/09-cycle-move-1-bd28f2a4.png)

*Move 1: slow is at B and fast is at C.*

### Second Move

`slow` moves to C (30). `fast` moves from C through D to E (50). Slow has now entered the loop.

![A and B are done. slow is at C 30 and fast is at E 50](images/linked-list-fast-slow-pointers/10-cycle-move-2-847d51f7.png)

*Move 2: slow enters the loop at C and fast is at E.*

From E, fast needs one step to reach C. So the gap is 1, and one more move will close it.

### Third Move

`slow` moves to D (40). `fast` moves from E back to C and then to D. Both are on D, so `slow == fast` and the list has a cycle.

![slow and fast are both at D 40](images/linked-list-fast-slow-pointers/11-cycle-meet-4dbb9c04.png)

*Move 3: both pointers meet at D, so the list has a cycle.*

| Move | slow | fast | Gap | Same node? |
|---|---|---|---|---|
| Start | A (10) | A (10) | slow not in loop | not checked |
| 1 | B (20) | C (30) | slow not in loop | no |
| 2 | C (30) | E (50) | 1 | no |
| 3 | D (40) | D (40) | 0 | **yes, cycle** |

Slow walked 3 steps and fast walked 6 steps. Fast went round the loop of length 3 exactly one more time than slow.

### A List Without a Cycle

Now run it on `10 → 20 → 30 → 40 → 50 → null`. `fast` goes 10 → 30 → 50 while `slow` goes 10 → 20 → 30. Then `fast.next` is `null`, so the loop stops and we return **false**.

## 6. Finding the Cycle Start

Knowing that a cycle exists is often not enough. Many problems ask for the node where the cycle begins. In our list that is C (30).

There is a neat trick. After slow and fast meet, put a new pointer `p` on the head. Move `p` and `slow` one step at a time. The node where they meet is the cycle start.

### Why the Trick Works

We need three distances. **a** is the number of steps from the head to the cycle start. **b** is the number of steps from the cycle start to the meeting point. **L** is the cycle length.

| Name | Meaning | In our list |
|---|---|---|
| a | head to cycle start | A → B → C, so 2 |
| b | cycle start to meeting point | C → D, so 1 |
| L | cycle length | C, D, E, so 3 |

When they meet, slow has walked a + b steps. Fast has walked twice as much, which is 2(a + b).

Fast walked the same a + b steps and then some extra full laps of the loop. Call the number of extra laps k. So 2(a + b) = a + b + kL, where k is at least 1.

Take a + b away from both sides and you get **a + b = kL**. In other words a = kL − b.

Now picture slow sitting at the meeting point, b steps past the cycle start. If it walks a = kL − b more steps, it has walked kL steps from the cycle start. That is k full laps, so it is back on the cycle start. `p` also reaches the cycle start after exactly a steps. So the two meet right there.

Check it with our numbers. Slow walked a + b = 2 + 1 = 3 steps and fast walked 6. Since 3 = 1 × 3, k is 1.

### Walk Both Pointers

`p` starts at A and `slow` stays at D, the meeting point.

![p is at A 10 and slow is at D 40, the meeting point](images/linked-list-fast-slow-pointers/12-entry-reset-a6c5a995.png)

*Phase two: p starts at the head and slow stays at the meeting point.*

| Move | p | slow | Same node? |
|---|---|---|---|
| Start | A (10) | D (40) | no |
| 1 | B (20) | E (50) | no |
| 2 | C (30) | C (30) | **yes** |

After a = 2 moves both pointers are on C. So the cycle starts at **C (30)**.

![p and slow are both at C 30, the start of the cycle](images/linked-list-fast-slow-pointers/13-entry-found-d59d1cf3.png)

*They meet at C, the first node of the loop.*

> **Note:** In this phase both pointers move **one** step at a time. If one of them still moves two steps, the trick breaks.

## 7. Code Implementation

The code has three functions. `middleNode` returns the middle node, or the second middle for an even list. `hasCycle` returns true when the list has a cycle. `cycleStart` returns the node where the cycle begins, or null if there is no cycle.

`buildList` is a small helper that turns an array into a linked list. The `main` function runs every example from this doc. C# uses PascalCase names and Python uses snake_case names.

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
    Node* head = nullptr;
    Node* tail = nullptr;
    for (int v : values) {
        Node* node = new Node(v);
        if (head == nullptr) {
            head = node;
        } else {
            tail->next = node;
        }
        tail = node;
    }
    return head;
}

Node* middleNode(Node* head) {
    Node* slow = head;
    Node* fast = head;
    while (fast != nullptr && fast->next != nullptr) {
        slow = slow->next;
        fast = fast->next->next;
    }
    return slow;
}

bool hasCycle(Node* head) {
    Node* slow = head;
    Node* fast = head;
    while (fast != nullptr && fast->next != nullptr) {
        slow = slow->next;
        fast = fast->next->next;
        if (slow == fast) {
            return true;
        }
    }
    return false;
}

Node* cycleStart(Node* head) {
    Node* slow = head;
    Node* fast = head;
    while (fast != nullptr && fast->next != nullptr) {
        slow = slow->next;
        fast = fast->next->next;
        if (slow == fast) {
            Node* p = head;
            while (p != slow) {
                p = p->next;
                slow = slow->next;
            }
            return p;
        }
    }
    return nullptr;
}

int main() {
    Node* odd = buildList({10, 20, 30, 40, 50});
    Node* even = buildList({10, 20, 30, 40});
    cout << middleNode(odd)->val << endl;
    cout << middleNode(even)->val << endl;
    cout << boolalpha << hasCycle(odd) << endl;
    odd->next->next->next->next->next = odd->next->next;
    cout << hasCycle(odd) << endl;
    cout << cycleStart(odd)->val << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static Node buildList(int[] values) {
        Node head = null;
        Node tail = null;
        for (int v : values) {
            Node node = new Node(v);
            if (head == null) {
                head = node;
            } else {
                tail.next = node;
            }
            tail = node;
        }
        return head;
    }

    static Node middleNode(Node head) {
        Node slow = head;
        Node fast = head;
        while (fast != null && fast.next != null) {
            slow = slow.next;
            fast = fast.next.next;
        }
        return slow;
    }

    static boolean hasCycle(Node head) {
        Node slow = head;
        Node fast = head;
        while (fast != null && fast.next != null) {
            slow = slow.next;
            fast = fast.next.next;
            if (slow == fast) {
                return true;
            }
        }
        return false;
    }

    static Node cycleStart(Node head) {
        Node slow = head;
        Node fast = head;
        while (fast != null && fast.next != null) {
            slow = slow.next;
            fast = fast.next.next;
            if (slow == fast) {
                Node p = head;
                while (p != slow) {
                    p = p.next;
                    slow = slow.next;
                }
                return p;
            }
        }
        return null;
    }

    public static void main(String[] args) {
        Node odd = buildList(new int[]{10, 20, 30, 40, 50});
        Node even = buildList(new int[]{10, 20, 30, 40});
        System.out.println(middleNode(odd).val);
        System.out.println(middleNode(even).val);
        System.out.println(hasCycle(odd));
        odd.next.next.next.next.next = odd.next.next;
        System.out.println(hasCycle(odd));
        System.out.println(cycleStart(odd).val);
    }
}

class Node {
    int val;
    Node next;

    Node(int val) {
        this.val = val;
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
    head = None
    tail = None
    for v in values:
        node = Node(v)
        if head is None:
            head = node
        else:
            tail.next = node
        tail = node
    return head


def middle_node(head):
    slow = head
    fast = head
    while fast is not None and fast.next is not None:
        slow = slow.next
        fast = fast.next.next
    return slow


def has_cycle(head):
    slow = head
    fast = head
    while fast is not None and fast.next is not None:
        slow = slow.next
        fast = fast.next.next
        if slow is fast:
            return True
    return False


def cycle_start(head):
    slow = head
    fast = head
    while fast is not None and fast.next is not None:
        slow = slow.next
        fast = fast.next.next
        if slow is fast:
            p = head
            while p is not slow:
                p = p.next
                slow = slow.next
            return p
    return None


if __name__ == "__main__":
    odd = build_list([10, 20, 30, 40, 50])
    even = build_list([10, 20, 30, 40])
    print(middle_node(odd).val)
    print(middle_node(even).val)
    print(has_cycle(odd))
    odd.next.next.next.next.next = odd.next.next
    print(has_cycle(odd))
    print(cycle_start(odd).val)

```

**csharp**

```csharp
using System;

class Node
{
    public int Val;
    public Node Next;

    public Node(int val)
    {
        Val = val;
    }
}

class Program
{
    static Node BuildList(int[] values)
    {
        Node head = null;
        Node tail = null;
        foreach (int v in values)
        {
            Node node = new Node(v);
            if (head == null)
            {
                head = node;
            }
            else
            {
                tail.Next = node;
            }
            tail = node;
        }
        return head;
    }

    static Node MiddleNode(Node head)
    {
        Node slow = head;
        Node fast = head;
        while (fast != null && fast.Next != null)
        {
            slow = slow.Next;
            fast = fast.Next.Next;
        }
        return slow;
    }

    static bool HasCycle(Node head)
    {
        Node slow = head;
        Node fast = head;
        while (fast != null && fast.Next != null)
        {
            slow = slow.Next;
            fast = fast.Next.Next;
            if (slow == fast)
            {
                return true;
            }
        }
        return false;
    }

    static Node CycleStart(Node head)
    {
        Node slow = head;
        Node fast = head;
        while (fast != null && fast.Next != null)
        {
            slow = slow.Next;
            fast = fast.Next.Next;
            if (slow == fast)
            {
                Node p = head;
                while (p != slow)
                {
                    p = p.Next;
                    slow = slow.Next;
                }
                return p;
            }
        }
        return null;
    }

    static void Main()
    {
        Node odd = BuildList(new int[] { 10, 20, 30, 40, 50 });
        Node even = BuildList(new int[] { 10, 20, 30, 40 });
        Console.WriteLine(MiddleNode(odd).Val);
        Console.WriteLine(MiddleNode(even).Val);
        Console.WriteLine(HasCycle(odd));
        odd.Next.Next.Next.Next.Next = odd.Next.Next;
        Console.WriteLine(HasCycle(odd));
        Console.WriteLine(CycleStart(odd).Val);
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
	var head, tail *Node
	for _, v := range values {
		node := &Node{val: v}
		if head == nil {
			head = node
		} else {
			tail.next = node
		}
		tail = node
	}
	return head
}

func middleNode(head *Node) *Node {
	slow, fast := head, head
	for fast != nil && fast.next != nil {
		slow = slow.next
		fast = fast.next.next
	}
	return slow
}

func hasCycle(head *Node) bool {
	slow, fast := head, head
	for fast != nil && fast.next != nil {
		slow = slow.next
		fast = fast.next.next
		if slow == fast {
			return true
		}
	}
	return false
}

func cycleStart(head *Node) *Node {
	slow, fast := head, head
	for fast != nil && fast.next != nil {
		slow = slow.next
		fast = fast.next.next
		if slow == fast {
			p := head
			for p != slow {
				p = p.next
				slow = slow.next
			}
			return p
		}
	}
	return nil
}

func main() {
	odd := buildList([]int{10, 20, 30, 40, 50})
	even := buildList([]int{10, 20, 30, 40})
	fmt.Println(middleNode(odd).val)
	fmt.Println(middleNode(even).val)
	fmt.Println(hasCycle(odd))
	odd.next.next.next.next.next = odd.next.next
	fmt.Println(hasCycle(odd))
	fmt.Println(cycleStart(odd).val)
}

```

- The loop condition `fast != null && fast.next != null` checks both nodes that fast is about to use. Without it `fast.next.next` would crash at the end of a straight list.
- In `hasCycle` the check `slow == fast` comes after the move. Both pointers start on the head, so a check before the first move would always report a cycle.
- We compare node references, not values. Two different nodes can hold the same value. In Python the code uses `is` for this.
- `cycleStart` first runs the same detection loop. After the meeting it walks `p` from the head and `slow` from the meeting point, one step each, until they are the same node.
- In `main` the line `odd.next.next.next.next.next = odd.next.next` makes 50 point back to 30. That builds the A to E cycle from the dry run.
- The program prints 30, 30, false, true and 30. Python and C# print True and False with a capital letter. These match the dry runs.

## 8. Time and Space Complexity

Every function uses a fixed number of pointers. None of them ever needs a second full pass or a stored copy of the nodes.

| Approach | Time | Space | Why |
|---|---|---|---|
| Middle, naive | O(n) | O(1) | One walk to count, then n / 2 more steps |
| Cycle, hash set | O(n) | O(n) | Stores every visited node |
| middleNode | O(n) | O(1) | One pass, about n / 2 moves |
| hasCycle | O(n) | O(1) | They meet within n moves |
| cycleStart | O(n) | O(1) | Detection plus a more moves |

For the middle both ways are O(n). The fast and slow version simply does it in one pass instead of two.

Why does detection finish within n moves? Slow reaches the cycle start after a moves. At that moment the gap is less than L and it drops by one per move. So they meet in fewer than L more moves. That is fewer than a + L moves in total, and a + L is the number of nodes n.

In our example a = 2 and L = 3, so n = 5. Detection took 3 moves, which is fewer than 5.

Space is O(1) because we only keep two or three pointers, however long the list is.

## 9. Common Mistakes

These are the bugs beginners hit most often with fast and slow pointers.

- **Checking only `fast != null`.** On a straight list `fast.next` can be null, and then `fast.next.next` crashes. Fix: check `fast != null && fast.next != null` before every move.
- **Comparing before moving.** Both pointers start on the head, so `slow == fast` is true at once. Fix: move both pointers first and compare after.
- **Comparing values instead of nodes.** In `7 → 7 → 7` slow and fast see equal values after one move even though there is no cycle. Fix: compare the node references themselves.
- **Expecting the first middle in an even list.** The usual loop stops on the second middle, which is 30 in 10 → 20 → 30 → 40. Fix: if the problem wants 20, loop while `fast.next` and `fast.next.next` are not null.
- **Moving two steps in the second phase.** When you look for the cycle start, `p` and `slow` must both move one step. Fix: only the starting point changes in phase two and both speeds stay at 1.
- **Forgetting the empty list.** If `head` is null then `middleNode` returns null. Code that reads `.val` on it will crash. Fix: handle a null head before you use the result.

## 10. When To Use It

Look for these signals in the problem statement.

- It works on a **singly linked list** and asks for one pass or no extra memory.
- It asks for the **middle** node or to split a list into two halves.
- It asks whether a list has a **cycle** or where the cycle **starts**.
- It has a **next step rule** such as replacing a number by the sum of the squares of its digits. Applying the rule again and again forms a hidden linked list that may loop.

![Decision: if the problem walks a linked list or a next step rule and asks for the middle or a cycle, use fast and slow pointers](images/linked-list-fast-slow-pointers/14-when-to-use-9ea2b0db.png)

*First check for a list or a next step rule, then check what it asks for.*

### Classic Problems

- Middle of the Linked List, LeetCode 876 (the middle example above)
- Linked List Cycle, LeetCode 141 (the cycle example above)
- Linked List Cycle II, LeetCode 142 (finding the cycle start)
- Happy Number, LeetCode 202 (a cycle in a next step rule)
- Palindrome Linked List, LeetCode 234 (find the middle, then reverse the second half)

> **Note:** **Remove Nth Node From End** (LeetCode 19) is a close cousin. There both pointers move at the same speed, but fast starts n nodes ahead. When fast reaches `null`, slow is on the nth node from the end.

## 11. Key Takeaways

- Fast and slow pointers walk one list with two pointers. Slow moves 1 node per step and fast moves 2.
- Loop while `fast` and `fast.next` are not null. When it stops, slow is at the middle. For an even list that is the second middle.
- In a cycle fast gains exactly one node per move on slow, so they must meet. If fast reaches null there is no cycle.
- To find the cycle start, put `p` on the head and keep slow at the meeting point. Move both one step at a time until they meet. This works because a = kL − b.
- All three tasks run in O(n) time with O(1) extra space. The hash set way needs O(n) space.
- Reach for it when a list problem asks for a middle, a cycle or a split. Next step rules like Happy Number count too.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Middle of the Linked List](https://leetcode.com/problems/middle-of-the-linked-list/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/middle-of-the-linked-list.md) |
| 2 | [Linked List Cycle II](https://leetcode.com/problems/linked-list-cycle-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/linked-list-cycle-ii.md) |
| 3 | [Intersection of Two Linked Lists](https://leetcode.com/problems/intersection-of-two-linked-lists/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/intersection-of-two-linked-lists.md) |
| 4 | [Happy Number](https://leetcode.com/problems/happy-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/happy-number.md) |
