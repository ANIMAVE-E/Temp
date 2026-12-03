# Advanced Linked List Techniques

*Linked List › Advanced Linked List*

Source: https://algorithmxlr8.io/dsa-topic/linked-list-advanced

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/linked-list-advanced-c4e242d12c7fe4a5a3f9.mp4)

[![Video lesson](images/linked-list-advanced/video-poster.webp)](https://media.algorithmxlr8.io/dsa/linked-list-advanced-c4e242d12c7fe4a5a3f9.mp4)

## Introduction

This doc covers the **advanced linked list techniques** that harder interview problems are built on. You already know how to walk a list and insert or delete one node. Here you learn to rewire many links at once without losing a single node.

Think of a train. To change the order of the coaches nobody repaints them. The workers unhook a coupling, hold the loose end safely and hook it somewhere else. Linked list problems work the same way. You change the `next` links and never copy the values.

Merging lists, reversing part of a list and reordering a list are among the most asked interview questions. They all reuse three small tools. These are the **dummy node**, the **three pointer reversal** and **fast and slow pointers**.

By the end you will be able to solve seven classic linked list problems in O(n) time with O(1) extra space.

![Three tools of advanced linked lists and the problems each one solves](images/linked-list-advanced/01-overview-8a3d61cd.png)

*Three small tools power every problem in this doc.*

## 1. The Problem It Solves

Start with the first problem. Merge two sorted lists into one sorted list. Our lists are `A = 2 → 4 → 6` and `B = 1 → 3 → 5`. The answer should be `1 → 2 → 3 → 4 → 5 → 6`.

![List A is 2, 4, 6 and list B is 1, 3, 5, each ending in null](images/linked-list-advanced/02-merge-input-fa607d38.png)

*Two sorted lists. The smallest node overall is 1 at the front of B.*

### The Naive Way

The easy idea is to copy all values into an array, sort the array and build a brand new list. That costs O(n) extra memory and creates n new nodes.

Interviewers almost always ask you to reuse the nodes you were given. So you must change links instead of copying values.

### The Head Is a Special Case

So you try to link the existing nodes directly. At once you hit a question: **which node becomes the head of the new list?**

You cannot know before you compare. Here 1 is smaller than 2. So the head is node 1 from list B.

Without a helper you write one block of code just to pick the head. Then you write a second loop for every other node. The same trouble shows up in many other problems.

| Problem | Why the head is awkward |
|---|---|
| Merge two sorted lists | The head is unknown until the first compare |
| Remove every duplicate | In 1 → 1 → 2 the head itself is removed |
| Reverse from position 1 | The old head becomes the last node of the part |

Every special case is one more place for a bug. The techniques in this doc remove these cases.

## 2. The Core Idea

Two simple ideas solve almost every advanced linked list problem.

First, put a fake node called a **dummy node** in front of the real head. Now every real node has a node before it, the head too. You build or fix the list after the dummy and return `dummy.next` at the end.

![A dummy node points to 1, then 2, then 3 which is the tail, then null](images/linked-list-advanced/03-dummy-core-8a3f5a5d.png)

*The dummy sits before the real head. dummy.next is always the answer.*

Why does this work? The link `dummy.next` always points at whatever node is first right now. If the first node changes, that link changes with it. So the head needs no separate if.

Second, **save before you cut**. When you change `curr.next` you lose the only path to the rest of the list. So you first store it in a variable such as `next`. After that you are free to point `curr.next` anywhere.

> 💡 **Put a dummy node before the head whenever the head might change. Always save `curr.next` before you overwrite it.**

The other tools grow from this rule. The **three pointer reversal** keeps `prev` for the part already reversed and `curr` for the node being flipped. It keeps `next` for the saved rest of the list.

**Fast and slow pointers** find the middle. `fast` moves two steps for every one step of `slow`. When `fast` reaches the end, `slow` is halfway.

## 3. Dummy Node Technique

A **dummy node** is a node whose value we never read. We usually give it 0. It only gives us a fixed place to start.

A second pointer called `tail` always points at the last node of the list we are building. Adding a node is two lines: `tail.next = node` and then `tail = tail.next`.

### Merge Two Sorted Lists

Keep pointer `a` at the front of list A and pointer `b` at the front of list B. Each round, compare `a.val` with `b.val`. Attach the smaller node after `tail` and move that list's pointer one step.

When one list runs out, the other list is already sorted. Attach all of it with one link.

### Dry Run of the Merge

| Round | a | b | Attached | Merged list |
|---|---|---|---|---|
| 1 | 2 | 1 | 1 from B | 1 |
| 2 | 2 | 3 | 2 from A | 1 → 2 |
| 3 | 4 | 3 | 3 from B | 1 → 2 → 3 |
| 4 | 4 | 5 | 4 from A | 1 → 2 → 3 → 4 |
| 5 | 6 | 5 | 5 from B | 1 → 2 → 3 → 4 → 5 |
| end | 6 | null | rest of A | 1 → 2 → 3 → 4 → 5 → 6 |

Here is the state after round 3. The merged part is 1 → 2 → 3 and `tail` sits on 3. List a still holds 4 → 6 and list b holds 5.

![After round 3 the merged part is dummy, 1, 2, 3 with tail on 3. a holds 4 and 6. b holds 5](images/linked-list-advanced/04-merge-mid-e033cc47.png)

*After round 3. Each round moves exactly one node to the merged part.*

After round 5 list b is empty, so the loop stops. Then `tail.next = a` attaches 6. We return `dummy.next`, which is node 1.

> **Note:** Pick from `a` when the two values are equal (a.val ≤ b.val). Equal values then keep their original order. A merge like this is called **stable**.

## 4. Sub-List Reversal

Now reverse only a part of a list. Positions are counted from 1. Given `10 → 20 → 30 → 40 → 50` with `L = 2` and `R = 4`, reverse positions 2 to 4.

The answer is `10 → 40 → 30 → 20 → 50`. Nodes 10 and 50 do not move.

![Five nodes 10 to 50. prevNode points at 10. Positions 2 to 4 holding 20, 30, 40 are marked for reversal](images/linked-list-advanced/05-sublist-before-ee9c41bf.png)

*prevNode is the node just before the part. The part has 3 nodes.*

### Find the Node Before L

Start `prevNode` at the dummy and walk L − 1 = 1 step. It stops on 10, the node just before the part. `subHead` is the node right after it. Here that is 20.

Starting at the dummy matters. If L = 1 there is no real node before the part. The dummy fills that place.

### Reverse the Part

Run the usual reversal on exactly R − L + 1 = 3 nodes. Each turn saves `next` and flips `curr.next` back to `prev`. Then both pointers move one step.

| Turn | curr | Saved next | Link flipped | prev after | curr after |
|---|---|---|---|---|---|
| 1 | 20 | 30 | 20 → null | 20 | 30 |
| 2 | 30 | 40 | 30 → 20 | 30 | 40 |
| 3 | 40 | 50 | 40 → 30 | 40 | 50 |

### Reconnect Both Ends

After the loop `prev` is 40. It is the new front of the part, called **subTail** because it used to be the last node. `curr` is 50, the first node after the part, called **nextNode**.

Two links finish the job. `prevNode.next = prev` joins 10 to 40. `subHead.next = curr` joins 20 to 50.

![After reconnecting the list reads 10, 40, 30, 20, 50](images/linked-list-advanced/06-sublist-after-bf6dd10c.png)

*Two new links join the reversed part back into the list.*

> 💡 After a reversal the first node of the part is last. So `subHead` is the node that must link to the rest of the list.

## 5. K-Group Reversal

Split the list into groups of `k` nodes and reverse each full group. A last group with fewer than k nodes stays as it is.

With `1 → 2 → 3 → 4 → 5 → 6 → 7` and `k = 3` the answer is `3 → 2 → 1 → 6 → 5 → 4 → 7`.

![Nodes 1 to 7 split into group 1 with 1, 2, 3, group 2 with 4, 5, 6 and leftover 7](images/linked-list-advanced/07-kgroup-groups-e7ad4826.png)

*Two full groups get reversed. Node 7 is a short group and stays.*

### The Helper Pointers

- `groupPrev` is the node just before the current group. It starts at the dummy.
- `getKth(groupPrev, k)` walks k steps and returns the last node of the group. It returns null if fewer than k nodes are left.
- `kth` is that last node. `groupNext` is the node after the group and `subHead` is the first node of the group.

### Why prev Starts at groupNext

In a full reversal `prev` starts at null. Here it starts at `groupNext` instead. The first node of the group is flipped first. So it gets linked straight to the rest of the list and one reconnect is saved.

After the loop `kth` is the new front. So `groupPrev.next = kth` joins the left side. The old `subHead` is now the last node of the group. It becomes the next `groupPrev`.

![After round 1: dummy, 3, 2, 1, then 4. Node 1 is the new groupPrev](images/linked-list-advanced/08-kgroup-round1-f72d1767.png)

*After round 1. Node 1 already points at 4 because prev started at groupNext.*

### Dry Run With k Equal to 3

| Round | groupPrev | kth | groupNext | List after the round |
|---|---|---|---|---|
| 1 | dummy | 3 | 4 | 3 → 2 → 1 → 4 → 5 → 6 → 7 |
| 2 | 1 | 6 | 7 | 3 → 2 → 1 → 6 → 5 → 4 → 7 |
| 3 | 4 | null | none | stop, 7 stays |

In round 3 `getKth` finds only one node after 4. It returns null and the loop stops. The answer is **3 → 2 → 1 → 6 → 5 → 4 → 7**.

## 6. Removing Duplicates

In these problems the list is **sorted**. So equal values always sit next to each other. There are two versions of the problem and they need different code.

### Keep One Copy

Remove the extra copies and keep one of each value. `1 → 1 → 2 → 3 → 3 → 3 → 4` becomes `1 → 2 → 3 → 4`.

![List 1, 1, 2, 3, 3, 3, 4 with the second 1 and the last two 3s skipped](images/linked-list-advanced/09-dedup-keep-0e69ad65.png)

*Extra copies are skipped. The result is 1, 2, 3, 4.*

Walk with one pointer `ptr`. If `ptr.next` has the same value, unlink it with `ptr.next = ptr.next.next` and stay where you are. Move `ptr` only when the next value is different.

| Check | ptr | ptr.next | Action |
|---|---|---|---|
| 1 | 1 | 1 | equal, unlink it |
| 2 | 1 | 2 | different, move to 2 |
| 3 | 2 | 3 | different, move to 3 |
| 4 | 3 | 3 | equal, unlink it |
| 5 | 3 | 3 | equal, unlink it |
| 6 | 3 | 4 | different, move to 4 |
| 7 | 4 | null | stop |

Staying in place after an unlink is what handles three or more copies. In checks 4 and 5 `ptr` stays on the first 3 and removes both extra 3s.

### Remove Every Copy

Now any value that appears more than once must vanish completely. `1 → 2 → 3 → 3 → 4 → 4 → 5` becomes `1 → 2 → 5`.

![List 1, 2, 3, 3, 4, 4, 5 with both 3s and both 4s removed](images/linked-list-advanced/10-dedup-all-02fdf2ea.png)

*Every copy of a repeated value goes. The result is 1, 2, 5.*

Here the head itself may go. In `1 → 1 → 2` the answer is just `2`. So this version starts `prev` at a dummy node.

Look at `curr = prev.next`. If `curr` and the node after it share a value, store that value in `dupVal`. Then unlink nodes after `prev` as long as their value is `dupVal`. If they do not match, the value is unique and `prev` moves forward.

| Round | prev | curr | Repeated? | Action |
|---|---|---|---|---|
| 1 | dummy | 1 | no, next is 2 | prev moves to 1 |
| 2 | 1 | 2 | no, next is 3 | prev moves to 2 |
| 3 | 2 | 3 | yes, dupVal = 3 | unlink both 3s, 2 → 4 |
| 4 | 2 | 4 | yes, dupVal = 4 | unlink both 4s, 2 → 5 |
| 5 | 2 | 5 | no, next is null | prev moves to 5 |

See that `prev` does not move after a removal. The node that comes next could start another repeated group.

> **Note:** Keep One Copy never deletes the head, so it needs no dummy. Remove Every Copy can delete the head. So it needs one.

## 7. Flattening a Multilevel List

In this problem each node has two pointers. `next` points to the right as usual. `child` points down to a separate list or is null.

The goal is one flat list. Each child list must come right after its parent node and before the parent's old next node.

![Main list 1, 2, 3. Node 2 has a child list 4, 5, 6](images/linked-list-advanced/11-flatten-before-7fefe255.png)

*Node 2 has a child list. It must be placed between 2 and 3.*

Walk the list with `curr`. When `curr` has a child, do these four things.

- Save `curr.next` in `savedNext`. For node 2 that is 3.
- Point `curr.next` at the child and set `curr.child` to null. Now 2 points to 4.
- Walk `tail` to the last node of the child list. That is 6.
- Set `tail.next = savedNext`. Now 6 points to 3.

![Flat list 1, 2, 4, 5, 6, 3, null with the child list spliced between 2 and 3](images/linked-list-advanced/12-flatten-after-2c4da868.png)

*The child list is spliced in. Its tail 6 links to the saved node 3.*

### Dry Run of the Flatten

| curr | Has a child? | Action | List so far |
|---|---|---|---|
| 1 | no | move on | 1 → 2 → 3 |
| 2 | yes, 4 → 5 → 6 | splice it in | 1 → 2 → 4 → 5 → 6 → 3 |
| 4 | no | move on | same |
| 5 | no | move on | same |
| 6 | no | move on | same |
| 3 | no | move on, then stop | 1 → 2 → 4 → 5 → 6 → 3 |

> 💡 **Go depth first.** After a splice `curr` walks into the child list. So a child inside a child gets spliced in when `curr` reaches it.

> **Note:** LeetCode 430 uses a doubly linked list. There you also set `child.prev = curr` and `savedNext.prev = tail` when `savedNext` is not null. The idea stays the same.

## 8. Reorder List

Rearrange the list in the order first → last → second → second last and so on. `1 → 2 → 3 → 4 → 5` becomes `1 → 5 → 2 → 4 → 3`.

You cannot walk backwards in a singly linked list. So the trick is to reverse the second half. Then you pick nodes from the two halves one at a time.

### Find the Middle

Use **fast and slow pointers**. Both start at the head. Each round `slow` moves one step and `fast` moves two. The loop stops when `fast` or `fast.next` is null.

| Round | slow | fast |
|---|---|---|
| start | 1 | 1 |
| 1 | 2 | 3 |
| 2 | 3 | 5 |

Now `fast` is on 5 and `fast.next` is null. The loop stops with `slow` on 3, the middle.

### Cut and Reverse the Second Half

The second half starts at `slow.next`, which is 4. Set `slow.next = null` to cut the list in two. Then reverse `4 → 5` with prev, curr and next. It becomes `5 → 4`.

![First half 1, 2, 3 then null. Reversed second half 5, 4 then null](images/linked-list-advanced/13-reorder-halves-a0759166.png)

*Two separate lists after the cut and the reversal.*

### Merge the Halves Alternately

Now `p1` walks the first half and `p2` walks the reversed second half. Each round saves both next nodes as `next1` and `next2`. It links `p1 → p2 → next1` and moves both pointers on. The loop stops when `p2` is null.

| Round | p1 | p2 | Links made | List so far |
|---|---|---|---|---|
| 1 | 1 | 5 | 1 → 5 → 2 | 1 → 5 → 2 → 3 |
| 2 | 2 | 4 | 2 → 4 → 3 | 1 → 5 → 2 → 4 → 3 |
| 3 | 3 | null | none, stop | 1 → 5 → 2 → 4 → 3 |

![Final list 1, 5, 2, 4, 3, null](images/linked-list-advanced/14-reorder-after-97d8881e.png)

*The reordered list. Blue nodes came from the first half.*

The first half is never shorter than the second half. That is why the loop only checks `p2`. The middle node 3 ends up last.

## 9. Code Implementation

The program below has one function for each technique. Every function changes links only and never copies values. `main` builds the example lists from this doc and prints each result.

C# uses PascalCase method names. Python uses snake_case names. It writes `next_node` instead of `next` and `lst` instead of `list`, because both are built in names in Python.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

struct Node {
    int val;
    Node* next;
    Node* child;
    Node(int v) : val(v), next(nullptr), child(nullptr) {}
};

Node* build(const vector<int>& values) {
    Node dummy(0);
    Node* tail = &dummy;
    for (int v : values) {
        tail->next = new Node(v);
        tail = tail->next;
    }
    return dummy.next;
}

void printList(Node* head) {
    for (Node* p = head; p != nullptr; p = p->next) {
        cout << p->val << (p->next != nullptr ? " " : "");
    }
    cout << endl;
}

Node* mergeTwoLists(Node* a, Node* b) {
    Node dummy(0);
    Node* tail = &dummy;
    while (a != nullptr && b != nullptr) {
        if (a->val <= b->val) {
            tail->next = a;
            a = a->next;
        } else {
            tail->next = b;
            b = b->next;
        }
        tail = tail->next;
    }
    tail->next = (a != nullptr) ? a : b;
    return dummy.next;
}

Node* reverseBetween(Node* head, int L, int R) {
    Node dummy(0);
    dummy.next = head;
    Node* prevNode = &dummy;
    for (int i = 0; i < L - 1; i++) {
        prevNode = prevNode->next;
    }
    Node* subHead = prevNode->next;
    Node* prev = nullptr;
    Node* curr = subHead;
    for (int i = 0; i <= R - L; i++) {
        Node* next = curr->next;
        curr->next = prev;
        prev = curr;
        curr = next;
    }
    prevNode->next = prev;
    subHead->next = curr;
    return dummy.next;
}

Node* getKth(Node* curr, int k) {
    while (curr != nullptr && k > 0) {
        curr = curr->next;
        k--;
    }
    return curr;
}

Node* reverseKGroup(Node* head, int k) {
    Node dummy(0);
    dummy.next = head;
    Node* groupPrev = &dummy;
    while (true) {
        Node* kth = getKth(groupPrev, k);
        if (kth == nullptr) {
            break;
        }
        Node* groupNext = kth->next;
        Node* subHead = groupPrev->next;
        Node* prev = groupNext;
        Node* curr = subHead;
        for (int i = 0; i < k; i++) {
            Node* next = curr->next;
            curr->next = prev;
            prev = curr;
            curr = next;
        }
        groupPrev->next = kth;
        groupPrev = subHead;
    }
    return dummy.next;
}

Node* removeDuplicates(Node* head) {
    Node* ptr = head;
    while (ptr != nullptr && ptr->next != nullptr) {
        if (ptr->val == ptr->next->val) {
            ptr->next = ptr->next->next;
        } else {
            ptr = ptr->next;
        }
    }
    return head;
}

Node* removeAllDuplicates(Node* head) {
    Node dummy(0);
    dummy.next = head;
    Node* prev = &dummy;
    while (prev->next != nullptr) {
        Node* curr = prev->next;
        if (curr->next != nullptr && curr->val == curr->next->val) {
            int dupVal = curr->val;
            while (prev->next != nullptr && prev->next->val == dupVal) {
                prev->next = prev->next->next;
            }
        } else {
            prev = prev->next;
        }
    }
    return dummy.next;
}

Node* flatten(Node* head) {
    Node* curr = head;
    while (curr != nullptr) {
        if (curr->child != nullptr) {
            Node* child = curr->child;
            Node* savedNext = curr->next;
            curr->next = child;
            curr->child = nullptr;
            Node* tail = child;
            while (tail->next != nullptr) {
                tail = tail->next;
            }
            tail->next = savedNext;
        }
        curr = curr->next;
    }
    return head;
}

void reorderList(Node* head) {
    if (head == nullptr) {
        return;
    }
    Node* slow = head;
    Node* fast = head;
    while (fast != nullptr && fast->next != nullptr) {
        slow = slow->next;
        fast = fast->next->next;
    }
    Node* prev = nullptr;
    Node* curr = slow->next;
    slow->next = nullptr;
    while (curr != nullptr) {
        Node* next = curr->next;
        curr->next = prev;
        prev = curr;
        curr = next;
    }
    Node* p1 = head;
    Node* p2 = prev;
    while (p2 != nullptr) {
        Node* next1 = p1->next;
        Node* next2 = p2->next;
        p1->next = p2;
        p2->next = next1;
        p1 = next1;
        p2 = next2;
    }
}

int main() {
    printList(mergeTwoLists(build({2, 4, 6}), build({1, 3, 5})));
    printList(reverseBetween(build({10, 20, 30, 40, 50}), 2, 4));
    printList(reverseKGroup(build({1, 2, 3, 4, 5, 6, 7}), 3));
    printList(removeDuplicates(build({1, 1, 2, 3, 3, 3, 4})));
    printList(removeAllDuplicates(build({1, 2, 3, 3, 4, 4, 5})));
    Node* multi = build({1, 2, 3});
    multi->next->child = build({4, 5, 6});
    printList(flatten(multi));
    Node* list = build({1, 2, 3, 4, 5});
    reorderList(list);
    printList(list);
    return 0;
}

```

**java**

```java
public class Main {
    static class Node {
        int val;
        Node next;
        Node child;

        Node(int val) {
            this.val = val;
        }
    }

    static Node build(int... values) {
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
        for (Node p = head; p != null; p = p.next) {
            sb.append(p.val);
            if (p.next != null) {
                sb.append(" ");
            }
        }
        System.out.println(sb);
    }

    static Node mergeTwoLists(Node a, Node b) {
        Node dummy = new Node(0);
        Node tail = dummy;
        while (a != null && b != null) {
            if (a.val <= b.val) {
                tail.next = a;
                a = a.next;
            } else {
                tail.next = b;
                b = b.next;
            }
            tail = tail.next;
        }
        tail.next = (a != null) ? a : b;
        return dummy.next;
    }

    static Node reverseBetween(Node head, int L, int R) {
        Node dummy = new Node(0);
        dummy.next = head;
        Node prevNode = dummy;
        for (int i = 0; i < L - 1; i++) {
            prevNode = prevNode.next;
        }
        Node subHead = prevNode.next;
        Node prev = null;
        Node curr = subHead;
        for (int i = 0; i <= R - L; i++) {
            Node next = curr.next;
            curr.next = prev;
            prev = curr;
            curr = next;
        }
        prevNode.next = prev;
        subHead.next = curr;
        return dummy.next;
    }

    static Node getKth(Node curr, int k) {
        while (curr != null && k > 0) {
            curr = curr.next;
            k--;
        }
        return curr;
    }

    static Node reverseKGroup(Node head, int k) {
        Node dummy = new Node(0);
        dummy.next = head;
        Node groupPrev = dummy;
        while (true) {
            Node kth = getKth(groupPrev, k);
            if (kth == null) {
                break;
            }
            Node groupNext = kth.next;
            Node subHead = groupPrev.next;
            Node prev = groupNext;
            Node curr = subHead;
            for (int i = 0; i < k; i++) {
                Node next = curr.next;
                curr.next = prev;
                prev = curr;
                curr = next;
            }
            groupPrev.next = kth;
            groupPrev = subHead;
        }
        return dummy.next;
    }

    static Node removeDuplicates(Node head) {
        Node ptr = head;
        while (ptr != null && ptr.next != null) {
            if (ptr.val == ptr.next.val) {
                ptr.next = ptr.next.next;
            } else {
                ptr = ptr.next;
            }
        }
        return head;
    }

    static Node removeAllDuplicates(Node head) {
        Node dummy = new Node(0);
        dummy.next = head;
        Node prev = dummy;
        while (prev.next != null) {
            Node curr = prev.next;
            if (curr.next != null && curr.val == curr.next.val) {
                int dupVal = curr.val;
                while (prev.next != null && prev.next.val == dupVal) {
                    prev.next = prev.next.next;
                }
            } else {
                prev = prev.next;
            }
        }
        return dummy.next;
    }

    static Node flatten(Node head) {
        Node curr = head;
        while (curr != null) {
            if (curr.child != null) {
                Node child = curr.child;
                Node savedNext = curr.next;
                curr.next = child;
                curr.child = null;
                Node tail = child;
                while (tail.next != null) {
                    tail = tail.next;
                }
                tail.next = savedNext;
            }
            curr = curr.next;
        }
        return head;
    }

    static void reorderList(Node head) {
        if (head == null) {
            return;
        }
        Node slow = head;
        Node fast = head;
        while (fast != null && fast.next != null) {
            slow = slow.next;
            fast = fast.next.next;
        }
        Node prev = null;
        Node curr = slow.next;
        slow.next = null;
        while (curr != null) {
            Node next = curr.next;
            curr.next = prev;
            prev = curr;
            curr = next;
        }
        Node p1 = head;
        Node p2 = prev;
        while (p2 != null) {
            Node next1 = p1.next;
            Node next2 = p2.next;
            p1.next = p2;
            p2.next = next1;
            p1 = next1;
            p2 = next2;
        }
    }

    public static void main(String[] args) {
        printList(mergeTwoLists(build(2, 4, 6), build(1, 3, 5)));
        printList(reverseBetween(build(10, 20, 30, 40, 50), 2, 4));
        printList(reverseKGroup(build(1, 2, 3, 4, 5, 6, 7), 3));
        printList(removeDuplicates(build(1, 1, 2, 3, 3, 3, 4)));
        printList(removeAllDuplicates(build(1, 2, 3, 3, 4, 4, 5)));
        Node multi = build(1, 2, 3);
        multi.next.child = build(4, 5, 6);
        printList(flatten(multi));
        Node list = build(1, 2, 3, 4, 5);
        reorderList(list);
        printList(list);
    }
}

```

**python**

```python
class Node:
    def __init__(self, val):
        self.val = val
        self.next = None
        self.child = None


def build(values):
    dummy = Node(0)
    tail = dummy
    for v in values:
        tail.next = Node(v)
        tail = tail.next
    return dummy.next


def print_list(head):
    out = []
    p = head
    while p is not None:
        out.append(str(p.val))
        p = p.next
    print(" ".join(out))


def merge_two_lists(a, b):
    dummy = Node(0)
    tail = dummy
    while a is not None and b is not None:
        if a.val <= b.val:
            tail.next = a
            a = a.next
        else:
            tail.next = b
            b = b.next
        tail = tail.next
    tail.next = a if a is not None else b
    return dummy.next


def reverse_between(head, L, R):
    dummy = Node(0)
    dummy.next = head
    prev_node = dummy
    for _ in range(L - 1):
        prev_node = prev_node.next
    sub_head = prev_node.next
    prev, curr = None, sub_head
    for _ in range(R - L + 1):
        next_node = curr.next
        curr.next = prev
        prev = curr
        curr = next_node
    prev_node.next = prev
    sub_head.next = curr
    return dummy.next


def get_kth(curr, k):
    while curr is not None and k > 0:
        curr = curr.next
        k -= 1
    return curr


def reverse_k_group(head, k):
    dummy = Node(0)
    dummy.next = head
    group_prev = dummy
    while True:
        kth = get_kth(group_prev, k)
        if kth is None:
            break
        group_next = kth.next
        sub_head = group_prev.next
        prev, curr = group_next, sub_head
        for _ in range(k):
            next_node = curr.next
            curr.next = prev
            prev = curr
            curr = next_node
        group_prev.next = kth
        group_prev = sub_head
    return dummy.next


def remove_duplicates(head):
    ptr = head
    while ptr is not None and ptr.next is not None:
        if ptr.val == ptr.next.val:
            ptr.next = ptr.next.next
        else:
            ptr = ptr.next
    return head


def remove_all_duplicates(head):
    dummy = Node(0)
    dummy.next = head
    prev = dummy
    while prev.next is not None:
        curr = prev.next
        if curr.next is not None and curr.val == curr.next.val:
            dup_val = curr.val
            while prev.next is not None and prev.next.val == dup_val:
                prev.next = prev.next.next
        else:
            prev = prev.next
    return dummy.next


def flatten(head):
    curr = head
    while curr is not None:
        if curr.child is not None:
            child = curr.child
            saved_next = curr.next
            curr.next = child
            curr.child = None
            tail = child
            while tail.next is not None:
                tail = tail.next
            tail.next = saved_next
        curr = curr.next
    return head


def reorder_list(head):
    if head is None:
        return
    slow, fast = head, head
    while fast is not None and fast.next is not None:
        slow = slow.next
        fast = fast.next.next
    prev, curr = None, slow.next
    slow.next = None
    while curr is not None:
        next_node = curr.next
        curr.next = prev
        prev = curr
        curr = next_node
    p1, p2 = head, prev
    while p2 is not None:
        next1, next2 = p1.next, p2.next
        p1.next = p2
        p2.next = next1
        p1 = next1
        p2 = next2


if __name__ == "__main__":
    print_list(merge_two_lists(build([2, 4, 6]), build([1, 3, 5])))
    print_list(reverse_between(build([10, 20, 30, 40, 50]), 2, 4))
    print_list(reverse_k_group(build([1, 2, 3, 4, 5, 6, 7]), 3))
    print_list(remove_duplicates(build([1, 1, 2, 3, 3, 3, 4])))
    print_list(remove_all_duplicates(build([1, 2, 3, 3, 4, 4, 5])))
    multi = build([1, 2, 3])
    multi.next.child = build([4, 5, 6])
    print_list(flatten(multi))
    lst = build([1, 2, 3, 4, 5])
    reorder_list(lst)
    print_list(lst)

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Node
{
    public int val;
    public Node next;
    public Node child;

    public Node(int val)
    {
        this.val = val;
    }
}

class Program
{
    static Node Build(params int[] values)
    {
        Node dummy = new Node(0);
        Node tail = dummy;
        foreach (int v in values)
        {
            tail.next = new Node(v);
            tail = tail.next;
        }
        return dummy.next;
    }

    static void PrintList(Node head)
    {
        List<string> parts = new List<string>();
        for (Node p = head; p != null; p = p.next)
        {
            parts.Add(p.val.ToString());
        }
        Console.WriteLine(string.Join(" ", parts));
    }

    static Node MergeTwoLists(Node a, Node b)
    {
        Node dummy = new Node(0);
        Node tail = dummy;
        while (a != null && b != null)
        {
            if (a.val <= b.val)
            {
                tail.next = a;
                a = a.next;
            }
            else
            {
                tail.next = b;
                b = b.next;
            }
            tail = tail.next;
        }
        tail.next = (a != null) ? a : b;
        return dummy.next;
    }

    static Node ReverseBetween(Node head, int L, int R)
    {
        Node dummy = new Node(0);
        dummy.next = head;
        Node prevNode = dummy;
        for (int i = 0; i < L - 1; i++)
        {
            prevNode = prevNode.next;
        }
        Node subHead = prevNode.next;
        Node prev = null;
        Node curr = subHead;
        for (int i = 0; i <= R - L; i++)
        {
            Node next = curr.next;
            curr.next = prev;
            prev = curr;
            curr = next;
        }
        prevNode.next = prev;
        subHead.next = curr;
        return dummy.next;
    }

    static Node GetKth(Node curr, int k)
    {
        while (curr != null && k > 0)
        {
            curr = curr.next;
            k--;
        }
        return curr;
    }

    static Node ReverseKGroup(Node head, int k)
    {
        Node dummy = new Node(0);
        dummy.next = head;
        Node groupPrev = dummy;
        while (true)
        {
            Node kth = GetKth(groupPrev, k);
            if (kth == null)
            {
                break;
            }
            Node groupNext = kth.next;
            Node subHead = groupPrev.next;
            Node prev = groupNext;
            Node curr = subHead;
            for (int i = 0; i < k; i++)
            {
                Node next = curr.next;
                curr.next = prev;
                prev = curr;
                curr = next;
            }
            groupPrev.next = kth;
            groupPrev = subHead;
        }
        return dummy.next;
    }

    static Node RemoveDuplicates(Node head)
    {
        Node ptr = head;
        while (ptr != null && ptr.next != null)
        {
            if (ptr.val == ptr.next.val)
            {
                ptr.next = ptr.next.next;
            }
            else
            {
                ptr = ptr.next;
            }
        }
        return head;
    }

    static Node RemoveAllDuplicates(Node head)
    {
        Node dummy = new Node(0);
        dummy.next = head;
        Node prev = dummy;
        while (prev.next != null)
        {
            Node curr = prev.next;
            if (curr.next != null && curr.val == curr.next.val)
            {
                int dupVal = curr.val;
                while (prev.next != null && prev.next.val == dupVal)
                {
                    prev.next = prev.next.next;
                }
            }
            else
            {
                prev = prev.next;
            }
        }
        return dummy.next;
    }

    static Node Flatten(Node head)
    {
        Node curr = head;
        while (curr != null)
        {
            if (curr.child != null)
            {
                Node child = curr.child;
                Node savedNext = curr.next;
                curr.next = child;
                curr.child = null;
                Node tail = child;
                while (tail.next != null)
                {
                    tail = tail.next;
                }
                tail.next = savedNext;
            }
            curr = curr.next;
        }
        return head;
    }

    static void ReorderList(Node head)
    {
        if (head == null)
        {
            return;
        }
        Node slow = head;
        Node fast = head;
        while (fast != null && fast.next != null)
        {
            slow = slow.next;
            fast = fast.next.next;
        }
        Node prev = null;
        Node curr = slow.next;
        slow.next = null;
        while (curr != null)
        {
            Node next = curr.next;
            curr.next = prev;
            prev = curr;
            curr = next;
        }
        Node p1 = head;
        Node p2 = prev;
        while (p2 != null)
        {
            Node next1 = p1.next;
            Node next2 = p2.next;
            p1.next = p2;
            p2.next = next1;
            p1 = next1;
            p2 = next2;
        }
    }

    static void Main()
    {
        PrintList(MergeTwoLists(Build(2, 4, 6), Build(1, 3, 5)));
        PrintList(ReverseBetween(Build(10, 20, 30, 40, 50), 2, 4));
        PrintList(ReverseKGroup(Build(1, 2, 3, 4, 5, 6, 7), 3));
        PrintList(RemoveDuplicates(Build(1, 1, 2, 3, 3, 3, 4)));
        PrintList(RemoveAllDuplicates(Build(1, 2, 3, 3, 4, 4, 5)));
        Node multi = Build(1, 2, 3);
        multi.next.child = Build(4, 5, 6);
        PrintList(Flatten(multi));
        Node list = Build(1, 2, 3, 4, 5);
        ReorderList(list);
        PrintList(list);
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
	val   int
	next  *Node
	child *Node
}

func build(values ...int) *Node {
	dummy := &Node{}
	tail := dummy
	for _, v := range values {
		tail.next = &Node{val: v}
		tail = tail.next
	}
	return dummy.next
}

func printList(head *Node) {
	parts := []string{}
	for p := head; p != nil; p = p.next {
		parts = append(parts, fmt.Sprint(p.val))
	}
	fmt.Println(strings.Join(parts, " "))
}

func mergeTwoLists(a, b *Node) *Node {
	dummy := &Node{}
	tail := dummy
	for a != nil && b != nil {
		if a.val <= b.val {
			tail.next = a
			a = a.next
		} else {
			tail.next = b
			b = b.next
		}
		tail = tail.next
	}
	if a != nil {
		tail.next = a
	} else {
		tail.next = b
	}
	return dummy.next
}

func reverseBetween(head *Node, L, R int) *Node {
	dummy := &Node{next: head}
	prevNode := dummy
	for i := 0; i < L-1; i++ {
		prevNode = prevNode.next
	}
	subHead := prevNode.next
	var prev *Node
	curr := subHead
	for i := 0; i <= R-L; i++ {
		next := curr.next
		curr.next = prev
		prev = curr
		curr = next
	}
	prevNode.next = prev
	subHead.next = curr
	return dummy.next
}

func getKth(curr *Node, k int) *Node {
	for curr != nil && k > 0 {
		curr = curr.next
		k--
	}
	return curr
}

func reverseKGroup(head *Node, k int) *Node {
	dummy := &Node{next: head}
	groupPrev := dummy
	for {
		kth := getKth(groupPrev, k)
		if kth == nil {
			break
		}
		groupNext := kth.next
		subHead := groupPrev.next
		prev := groupNext
		curr := subHead
		for i := 0; i < k; i++ {
			next := curr.next
			curr.next = prev
			prev = curr
			curr = next
		}
		groupPrev.next = kth
		groupPrev = subHead
	}
	return dummy.next
}

func removeDuplicates(head *Node) *Node {
	ptr := head
	for ptr != nil && ptr.next != nil {
		if ptr.val == ptr.next.val {
			ptr.next = ptr.next.next
		} else {
			ptr = ptr.next
		}
	}
	return head
}

func removeAllDuplicates(head *Node) *Node {
	dummy := &Node{next: head}
	prev := dummy
	for prev.next != nil {
		curr := prev.next
		if curr.next != nil && curr.val == curr.next.val {
			dupVal := curr.val
			for prev.next != nil && prev.next.val == dupVal {
				prev.next = prev.next.next
			}
		} else {
			prev = prev.next
		}
	}
	return dummy.next
}

func flatten(head *Node) *Node {
	curr := head
	for curr != nil {
		if curr.child != nil {
			child := curr.child
			savedNext := curr.next
			curr.next = child
			curr.child = nil
			tail := child
			for tail.next != nil {
				tail = tail.next
			}
			tail.next = savedNext
		}
		curr = curr.next
	}
	return head
}

func reorderList(head *Node) {
	if head == nil {
		return
	}
	slow, fast := head, head
	for fast != nil && fast.next != nil {
		slow = slow.next
		fast = fast.next.next
	}
	var prev *Node
	curr := slow.next
	slow.next = nil
	for curr != nil {
		next := curr.next
		curr.next = prev
		prev = curr
		curr = next
	}
	p1, p2 := head, prev
	for p2 != nil {
		next1, next2 := p1.next, p2.next
		p1.next = p2
		p2.next = next1
		p1 = next1
		p2 = next2
	}
}

func main() {
	printList(mergeTwoLists(build(2, 4, 6), build(1, 3, 5)))
	printList(reverseBetween(build(10, 20, 30, 40, 50), 2, 4))
	printList(reverseKGroup(build(1, 2, 3, 4, 5, 6, 7), 3))
	printList(removeDuplicates(build(1, 1, 2, 3, 3, 3, 4)))
	printList(removeAllDuplicates(build(1, 2, 3, 3, 4, 4, 5)))
	multi := build(1, 2, 3)
	multi.next.child = build(4, 5, 6)
	printList(flatten(multi))
	list := build(1, 2, 3, 4, 5)
	reorderList(list)
	printList(list)
}

```

- `mergeTwoLists` attaches the smaller front node after `tail` each round. When one list ends, `tail.next` takes the rest of the other list.
- `reverseBetween` walks `prevNode` L − 1 steps from the dummy. It flips exactly R − L + 1 nodes and then makes the two reconnecting links.
- `getKth` returns null when fewer than k nodes are left. That is how `reverseKGroup` knows when to stop.
- `removeDuplicates` keeps `ptr` in place after an unlink. `removeAllDuplicates` starts at a dummy because the head may be removed.
- `flatten` saves `curr.next` before it points `curr.next` at the child. Then it joins the child's tail to the saved node.
- `reorderList` runs three passes. It finds the middle, reverses the second half and then merges the halves alternately.

Here is what `main` prints. Every line matches the dry runs above.

| Function | Input | Output |
|---|---|---|
| mergeTwoLists | 2 4 6 and 1 3 5 | 1 2 3 4 5 6 |
| reverseBetween | 10 20 30 40 50, L = 2, R = 4 | 10 40 30 20 50 |
| reverseKGroup | 1 2 3 4 5 6 7, k = 3 | 3 2 1 6 5 4 7 |
| removeDuplicates | 1 1 2 3 3 3 4 | 1 2 3 4 |
| removeAllDuplicates | 1 2 3 3 4 4 5 | 1 2 5 |
| flatten | 1 2 3, child of 2 is 4 5 6 | 1 2 4 5 6 3 |
| reorderList | 1 2 3 4 5 | 1 5 2 4 3 |

## 10. Time and Space Complexity

Every technique touches each node a small fixed number of times. None of them creates new nodes, so extra space stays O(1). Here n is the number of nodes.

| Operation | Time | Space | Why |
|---|---|---|---|
| Merge two sorted lists | O(n + m) | O(1) | Each node is attached once |
| Sub-list reversal | O(n) | O(1) | Walk L − 1 nodes, then flip R − L + 1 |
| K-group reversal | O(n) | O(1) | getKth and the flip touch each node once |
| Remove duplicates (both) | O(n) | O(1) | One walk, each unlink is O(1) |
| Flatten a multilevel list | O(n) | O(1) | Each node is visited and tail walked once |
| Reorder list | O(n) | O(1) | Three passes over at most n nodes |
| Copy to an array (naive) | O(n log n) with a sort | O(n) | Extra array and new nodes |

In the merge, n and m are the lengths of the two lists. Each round attaches one node, so there are at most n + m rounds.

K-group reversal looks like two nested loops. But `getKth` walks each group once and the flip touches each node once. The total is about 2n steps, which is O(n).

Flatten also has an inner loop. The tail walk only covers the one child list being spliced. Each child list is walked like this once, so the total stays O(n).

Recursive versions of these functions are shorter but use O(n) call stack space. The loop versions here keep the extra space at O(1).

## 11. Common Mistakes

These are the bugs beginners hit most often with linked list rewiring.

- **Losing the rest of the list.** Writing `curr.next = prev` before saving `curr.next` cuts off every node after `curr`. Fix: always save `next` first.
- **Returning the old head.** After a merge or a reversal the old `head` may not be first any more. Fix: return `dummy.next`.
- **Off by one in sub-list reversal.** You must walk L − 1 steps to reach `prevNode` and flip R − L + 1 nodes. Fix: test with L = 1 and with R equal to the list length.
- **Reversing the last short group.** In K-group reversal a group with fewer than k nodes must stay as it is. Fix: call `getKth` first and stop when it returns null.
- **Moving the pointer after an unlink.** In duplicate removal this skips a third copy or the next repeated group. Fix: move `ptr` or `prev` only when nothing was removed.
- **Forgetting to cut the list in reorder.** Without `slow.next = null` node 3 still points at 4 and the result has a cycle. Fix: cut before you reverse.

## 12. When To Use It

Look for these signals in the problem statement.

- The head might change. Merging lists or deleting nodes from the front are typical cases. Start with a dummy node.
- It asks you to reverse a part of the list, between two positions or in groups of k. Use the prev, curr and next flip.
- It needs the middle or pairs the last nodes with the first ones. Use fast and slow pointers and then reverse the second half.
- It says **in place** or O(1) extra space. Rewire the existing `next` links instead of copying values.
- A node has an extra pointer such as `child`. Splice the lists together by saving and restoring links.

![Decision chart: head can change leads to dummy node, links must flip leads to reversal, need the middle leads to fast and slow pointers](images/linked-list-advanced/15-when-to-use-cac5450f.png)

*Ask these questions in order to pick the right tool.*

### Classic Problems

- Merge Two Sorted Lists (LeetCode 21)
- Reverse Linked List II (LeetCode 92) and Reverse Nodes in k-Group (LeetCode 25)
- Remove Duplicates from Sorted List I and II (LeetCode 83 and 82)
- Flatten a Multilevel Doubly Linked List (LeetCode 430)
- Reorder List (LeetCode 143)

## 13. Key Takeaways

- Advanced linked list problems change `next` links. They never copy values, so extra space stays O(1).
- A dummy node before the head removes every special case for the head. Return `dummy.next` at the end.
- Save `curr.next` before you overwrite it. This one habit prevents most linked list bugs.
- Sub-list reversal and K-group reversal use the same prev, curr and next flip. Only the reconnect at the two ends is new.
- In a sorted list duplicates sit side by side. Stay in place after you unlink a node.
- Flattening splices each child list between its parent and the parent's saved next node.
- Reorder List joins three tools: fast and slow pointers, reversal and an alternate merge.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Copy List with Random Pointer](https://leetcode.com/problems/copy-list-with-random-pointer/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/copy-list-with-random-pointer.md) |
| 2 | [Flatten a Multilevel Doubly Linked List](https://leetcode.com/problems/flatten-a-multilevel-doubly-linked-list/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/flatten-a-multilevel-doubly-linked-list.md) |
| 3 | [Palindrome Linked List](https://leetcode.com/problems/palindrome-linked-list/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/palindrome-linked-list.md) |
