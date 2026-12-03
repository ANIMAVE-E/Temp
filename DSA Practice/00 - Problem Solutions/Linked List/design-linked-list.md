# Design Linked List

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: a dynamic array simulation versus a true doubly linked list with dummy sentinels and closer-end index walking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/design-linked-list

## 1. Problem Statement

Design a linked list, supporting: get(index) (return the value at index, or -1 if invalid), addAtHead(val), addAtTail(val), addAtIndex(index, val) (insert before the index-th node, or at the end if index equals the length, doing nothing if index is greater), and deleteAtIndex(index) (delete the index-th node, if valid).

![](../images/design-linked-list/1785021724094-382331067.png)

*A doubly linked list with dummy head/tail sentinels and a running size counter supports every operation efficiently*

| Aspect | Detail |
|---|---|
| Input | A sequence of operations (get, addAtHead, addAtTail, addAtIndex, deleteAtIndex), each with its own arguments |
| Output | For each get call, the value at that index (or -1 if invalid); other operations produce no direct output |
| Goal | Support all 5 operations efficiently, ideally O(1) for head/tail operations and O(n) (but with a small constant) for arbitrary-index operations |
| Constraints | 0 <= index, val <= 1000; at most 2000 calls will be made to get, addAtHead, addAtTail, addAtIndex, and deleteAtIndex |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need to support insertion/deletion at ARBITRARY positions efficiently | A doubly linked list, since it allows O(1) insertion/deletion once positioned at the right node (unlike an array, which needs an O(n) shift) |
| Both head and tail operations should be fast, and access can start from EITHER end | Dummy head AND tail sentinel nodes, plus a size counter to decide which end is closer to any given index |

---

## 3. Understand the Problem

This is a "design" problem: instead of solving one specific computation, a data structure must be built from scratch that correctly supports several different operations, matching the exact semantics of a real linked list.

> **Analogy: Building Your Own Line of People With Read/Insert/Remove Rules**
> 
> Like building a system to manage a line of people from scratch, where you need to support: "who is at position i?", "add someone to the very front," "add someone to the very back," "insert someone at an arbitrary position," and "remove the person at an arbitrary position." Keeping track of both ends of the line (not just the front) lets requests near the back be handled just as quickly as requests near the front, by simply starting the walk from whichever end is closer.

![](../images/design-linked-list/1785021725880-808623426.png)

*Dummy sentinels at both ends let every operation start its walk from whichever side is closer to the target index*

---

## 4. Understand with Examples

### Example: addAtHead(1), addAtTail(3), addAtIndex(1,2), get(1), deleteAtIndex(1), get(1)

| Operation | List state after | Return value |
|---|---|---|
| addAtHead(1) | [1] | - |
| addAtTail(3) | [1,3] | - |
| addAtIndex(1,2) | [1,2,3] | - |
| get(1) | [1,2,3] | 2 |
| deleteAtIndex(1) | [1,3] | - |
| get(1) | [1,3] | 3 |

---

## 5. How Should We Think?

Before using a plain array (whose insertions/deletions in the middle cost O(n) due to shifting), notice that a doubly linked list with sentinel nodes at both ends directly supports every required operation, letting access start from whichever end is closer to the target index.

> 💡 **Building the Intuition**
> 
> Observation 1: addAtHead and addAtTail are naturally O(1) on a doubly linked list, since both ends are directly reachable via sentinel nodes, with no shifting required.  
>   
> Observation 2: get(index), addAtIndex(index, val), and deleteAtIndex(index) all first require WALKING to the correct node, which costs O(index) or O(size - index) depending on which end the walk starts from.  
>   
> Observation 3: Maintaining a running size counter allows choosing, for ANY index, whichever end (head or tail) is closer, roughly halving the average walk distance compared to always starting from the head.  
>   
> Observation 4: Using DUMMY sentinel nodes for both the head and tail (rather than tracking real head/tail node references directly) elegantly avoids needing special-case logic for empty-list or boundary insertions/deletions, since every real node always has a genuine (possibly dummy) node on both sides.  
>   
> Recognizing that a doubly linked list with sentinels directly mirrors the operations this problem asks for is the key design insight.

This is a doubly linked list with dummy head and tail sentinels, plus a size counter, choosing the closer end to start each indexed walk from.

---

## 6. Brute Force Solution

Use a plain dynamic array (like a Python list or Java ArrayList) to simulate the linked list's values directly, relying on the array's own built-in insert/remove-at-index operations.

### Step by step algorithm

- get(index): directly index into the array (with bounds checking).
- addAtHead/addAtTail/addAtIndex: use the array's built-in insert operation at the appropriate position.
- deleteAtIndex: use the array's built-in remove operation at the given position (with bounds checking).

**python**

```python
class MyLinkedList:
    def __init__(self):
        self.data = []                                                     # a plain Python list simulates the linked list's values

    def get(self, index):
        if index < 0 or index >= len(self.data):
            return -1
        return self.data[index]

    def add_at_head(self, val):
        self.data.insert(0, val)                                           # O(n) shift, since everything after index 0 must move

    def add_at_tail(self, val):
        self.data.append(val)

    def add_at_index(self, index, val):
        if index > len(self.data):
            return
        if index < 0:
            index = 0
        self.data.insert(index, val)                                       # O(n) shift for any index other than the very end

    def delete_at_index(self, index):
        if 0 <= index < len(self.data):
            self.data.pop(index)                                           # O(n) shift, since everything after index must move


if __name__ == "__main__":
    ll = MyLinkedList()
    ll.add_at_head(1)
    ll.add_at_tail(3)
    ll.add_at_index(1, 2)
    print(ll.get(1))
    ll.delete_at_index(1)
    print(ll.get(1))
```

**java**

```java
import java.util.*;

public class Main {
    class MyLinkedList {
        List<Integer> data = new ArrayList<>();                                     // a plain ArrayList simulates the linked list's values

        int get(int index) {
            if (index < 0 || index >= data.size()) return -1;
            return data.get(index);
        }

        void addAtHead(int val) {
            data.add(0, val);                                                          // O(n) shift, since everything after index 0 must move
        }

        void addAtTail(int val) {
            data.add(val);
        }

        void addAtIndex(int index, int val) {
            if (index > data.size()) return;
            if (index < 0) index = 0;
            data.add(index, val);                                                      // O(n) shift for any index other than the very end
        }

        void deleteAtIndex(int index) {
            if (index >= 0 && index < data.size()) data.remove(index);                    // O(n) shift, since everything after index must move
        }
    }

    public static void main(String[] args) {
        MyLinkedList ll = new MyLinkedList();
        ll.addAtHead(1);
        ll.addAtTail(3);
        ll.addAtIndex(1, 2);
        System.out.println(ll.get(1));
        ll.deleteAtIndex(1);
        System.out.println(ll.get(1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyLinkedList {
public:
    vector<int> data;                                                                 // a plain vector simulates the linked list's values

    int get(int index) {
        if (index < 0 || index >= (int)data.size()) return -1;
        return data[index];
    }

    void addAtHead(int val) {
        data.insert(data.begin(), val);                                                  // O(n) shift, since everything after index 0 must move
    }

    void addAtTail(int val) {
        data.push_back(val);
    }

    void addAtIndex(int index, int val) {
        if (index > (int)data.size()) return;
        if (index < 0) index = 0;
        data.insert(data.begin() + index, val);                                            // O(n) shift for any index other than the very end
    }

    void deleteAtIndex(int index) {
        if (index >= 0 && index < (int)data.size()) data.erase(data.begin() + index);         // O(n) shift, since everything after index must move
    }
};

int main() {
    MyLinkedList ll;
    ll.addAtHead(1);
    ll.addAtTail(3);
    ll.addAtIndex(1, 2);
    cout << ll.get(1) << endl;
    ll.deleteAtIndex(1);
    cout << ll.get(1) << endl;
    return 0;
}
```

### Why the code is written this way

- Delegating to the array's built-in insert/remove operations keeps the code very short, at the cost of an O(n) shift on every insertion or deletion not at the very end.
- get(index) is naturally O(1) on an array, unlike on an actual linked list, which is the main advantage this brute force has, at the expense of slow inserts/deletes.

---

## 7. Analyze the Brute Force

Correctly implements every required operation's semantics, since the array's built-in operations behave exactly as specified.

> **Time and Space Complexity**
> 
> **Time:** get is O(1); addAtHead, addAtIndex, and deleteAtIndex are O(n) in the worst case, due to shifting all subsequent elements.  
> **Space:** O(n) for the underlying array.

**Limitation:** while simple, this does not actually implement a "linked list" in spirit (get should typically be the SLOW operation, and insert/delete should be fast once positioned); a true doubly linked list with sentinels matches the intended data structure more faithfully, and can start indexed walks from whichever end is closer.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force uses an array, where get is fast but insert/delete are slow (shifting). Instead, build an actual doubly linked list with a dummy head sentinel and a dummy tail sentinel, plus a running size counter. For any index-based operation, walk from whichever sentinel (head or tail) is closer to that index, based on comparing the index to size/2. Insertion and deletion, once positioned at the correct node, are then simple O(1) pointer re-links.

Maintain head and tail dummy sentinels, connected to each other when empty, and a size counter. A helper nodeAt(index) walks from head.next forward if index < size/2, or from tail.prev backward otherwise. addAtHead/addAtTail directly insert before head.next/tail respectively (O(1)). addAtIndex walks to (or past, for the very end) the correct position and inserts before it. deleteAtIndex walks to the correct node and unlinks it.

---

## 9. Optimized Solution

Maintain a doubly linked list with dummy head/tail sentinels and a size counter, always starting indexed walks from whichever end is closer.

### Dry run for addAtHead(1), addAtTail(3), addAtIndex(1,2), get(1)

| Operation | Internal state (real nodes only) | size |
|---|---|---|
| addAtHead(1) | [1] | 1 |
| addAtTail(3) | [1,3] | 2 |
| addAtIndex(1,2) | index 1 < size/2? size is 2, so 1 < 1 is false: walk from tail.prev backward 0 steps, landing on node 3; insert 2 before it: [1,2,3] | 3 |
| get(1) | index 1 < size/2 (1 < 1.5): walk from head.next forward 1 step, landing on node 2 | 3 |

> **Final answer**
> 
> get(1) correctly returns 2, matching the expected result.

**python**

```python
class ListNode:
    def __init__(self, val=0):
        self.val = val
        self.prev = None
        self.next = None

class MyLinkedList:
    def __init__(self):
        self.head = ListNode()                                              # dummy head sentinel (never holds real data)
        self.tail = ListNode()                                              # dummy tail sentinel (never holds real data)
        self.head.next = self.tail
        self.tail.prev = self.head
        self.size = 0

    def _node_at(self, index):
        if index < self.size // 2:                                         # walk from whichever END is closer to index
            node = self.head.next
            for _ in range(index):
                node = node.next
        else:
            node = self.tail.prev
            for _ in range(self.size - 1 - index):
                node = node.prev
        return node

    def get(self, index):
        if index < 0 or index >= self.size:
            return -1
        return self._node_at(index).val

    def add_at_head(self, val):
        self._insert_before(self.head.next, val)

    def add_at_tail(self, val):
        self._insert_before(self.tail, val)

    def add_at_index(self, index, val):
        if index > self.size:
            return
        if index < 0:
            index = 0
        target = self.tail if index == self.size else self._node_at(index)
        self._insert_before(target, val)

    def delete_at_index(self, index):
        if index < 0 or index >= self.size:
            return
        node = self._node_at(index)
        node.prev.next = node.next
        node.next.prev = node.prev
        self.size -= 1

    def _insert_before(self, node, val):
        new_node = ListNode(val)
        new_node.prev = node.prev
        new_node.next = node
        node.prev.next = new_node
        node.prev = new_node
        self.size += 1


if __name__ == "__main__":
    ll = MyLinkedList()
    ll.add_at_head(1)
    ll.add_at_tail(3)
    ll.add_at_index(1, 2)
    print(ll.get(1))
    ll.delete_at_index(1)
    print(ll.get(1))
```

**java**

```java
import java.util.*;

public class Main {
    class ListNode {
        int val;
        ListNode prev, next;
        ListNode(int val) { this.val = val; }
    }

    class MyLinkedList {
        ListNode head = new ListNode(0);                                                // dummy head sentinel (never holds real data)
        ListNode tail = new ListNode(0);                                                // dummy tail sentinel (never holds real data)
        int size = 0;

        MyLinkedList() {
            head.next = tail;
            tail.prev = head;
        }

        ListNode nodeAt(int index) {
            ListNode node;
            if (index < size / 2) {                                                       // walk from whichever END is closer to index
                node = head.next;
                for (int i = 0; i < index; i++) node = node.next;
            } else {
                node = tail.prev;
                for (int i = 0; i < size - 1 - index; i++) node = node.prev;
            }
            return node;
        }

        int get(int index) {
            if (index < 0 || index >= size) return -1;
            return nodeAt(index).val;
        }

        void addAtHead(int val) { insertBefore(head.next, val); }

        void addAtTail(int val) { insertBefore(tail, val); }

        void addAtIndex(int index, int val) {
            if (index > size) return;
            if (index < 0) index = 0;
            ListNode target = (index == size) ? tail : nodeAt(index);
            insertBefore(target, val);
        }

        void deleteAtIndex(int index) {
            if (index < 0 || index >= size) return;
            ListNode node = nodeAt(index);
            node.prev.next = node.next;
            node.next.prev = node.prev;
            size--;
        }

        void insertBefore(ListNode node, int val) {
            ListNode newNode = new ListNode(val);
            newNode.prev = node.prev;
            newNode.next = node;
            node.prev.next = newNode;
            node.prev = newNode;
            size++;
        }
    }

    public static void main(String[] args) {
        MyLinkedList ll = new MyLinkedList();
        ll.addAtHead(1);
        ll.addAtTail(3);
        ll.addAtIndex(1, 2);
        System.out.println(ll.get(1));
        ll.deleteAtIndex(1);
        System.out.println(ll.get(1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct ListNode {
    int val;
    ListNode *prev = nullptr, *next = nullptr;
    ListNode(int val) : val(val) {}
};

class MyLinkedList {
public:
    ListNode* head = new ListNode(0);                                                   // dummy head sentinel (never holds real data)
    ListNode* tail = new ListNode(0);                                                    // dummy tail sentinel (never holds real data)
    int size = 0;

    MyLinkedList() {
        head->next = tail;
        tail->prev = head;
    }

    ListNode* nodeAt(int index) {
        ListNode* node;
        if (index < size / 2) {                                                            // walk from whichever END is closer to index
            node = head->next;
            for (int i = 0; i < index; i++) node = node->next;
        } else {
            node = tail->prev;
            for (int i = 0; i < size - 1 - index; i++) node = node->prev;
        }
        return node;
    }

    int get(int index) {
        if (index < 0 || index >= size) return -1;
        return nodeAt(index)->val;
    }

    void addAtHead(int val) { insertBefore(head->next, val); }

    void addAtTail(int val) { insertBefore(tail, val); }

    void addAtIndex(int index, int val) {
        if (index > size) return;
        if (index < 0) index = 0;
        ListNode* target = (index == size) ? tail : nodeAt(index);
        insertBefore(target, val);
    }

    void deleteAtIndex(int index) {
        if (index < 0 || index >= size) return;
        ListNode* node = nodeAt(index);
        node->prev->next = node->next;
        node->next->prev = node->prev;
        size--;
    }

    void insertBefore(ListNode* node, int val) {
        ListNode* newNode = new ListNode(val);
        newNode->prev = node->prev;
        newNode->next = node;
        node->prev->next = newNode;
        node->prev = newNode;
        size++;
    }
};

int main() {
    MyLinkedList ll;
    ll.addAtHead(1);
    ll.addAtTail(3);
    ll.addAtIndex(1, 2);
    cout << ll.get(1) << endl;
    ll.deleteAtIndex(1);
    cout << ll.get(1) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** addAtHead/addAtTail are O(1); get, addAtIndex, and deleteAtIndex are O(min(index, size - index)), roughly halving the average walk distance compared to always starting from one end.  
> **Space:** O(n) for the n real nodes, plus O(1) fixed overhead for the two sentinels.

### Why This Works

The dummy sentinels guarantee that EVERY real node (and even an empty list's "virtual" boundary) always has a genuine node on both sides, eliminating null-pointer special cases entirely from the insertion and deletion logic. Choosing which end to walk from based on comparing the index to size/2 never changes the CORRECTNESS of the result, only how quickly that correct node is reached.

| Case | What happens |
|---|---|
| index closer to the front (index < size/2) | Walk forward from head.next |
| index closer to the back (index >= size/2) | Walk backward from tail.prev |
| addAtIndex with index == size (insert at the very end) | Insert directly before the tail sentinel, avoiding an unnecessary walk |

### Code walkthrough

- The two sentinels are linked to each other in the constructor, correctly representing an empty list without any real nodes.
- insertBefore(node, val) is a single shared helper used by addAtHead, addAtTail, and addAtIndex, since inserting before a target node is exactly the same operation regardless of which "logical" operation triggered it.
- nodeAt(index) is the only place that needs to decide which end to walk from, keeping that logic centralized and reused by get, addAtIndex, and deleteAtIndex.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (dynamic array) | get: O(1); insert/delete: O(n) | O(n) | Fast reads, but slow arbitrary-position modifications due to shifting |
| Optimized (doubly linked list with sentinels) | All ops: O(min(index, size - index)) | O(n) | Matches the true "linked list" performance profile, halving average walk distance via closer-end selection |

---

## 11. Key Takeaways

Designing a custom linked list from scratch is best served by dummy sentinel nodes at BOTH ends (avoiding null-pointer special cases entirely) combined with a size counter that lets every indexed operation start its walk from whichever end is closer.

### Common mistakes

- Not using sentinel nodes, leading to awkward special-case handling for empty-list operations or head/tail insertions and deletions.
- Always walking from the head regardless of the target index, missing the "start from the closer end" optimization that roughly halves average walk distance.
- Off-by-one errors in addAtIndex, particularly the boundary case where index equals the current size (insert at the very end).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| get on an empty list, or any out-of-range index | Returns -1 |
| addAtIndex with index equal to the current size | Inserts at the very end, equivalent to addAtTail |
| addAtIndex with a negative index, or greater than size | Treated as index 0 (if negative) or ignored (if greater than size), per the problem's specification |

### Interview tips

- Explicitly justifying the choice of dummy sentinels at BOTH ends (not just one) up front demonstrates awareness of exactly which edge cases they eliminate.

> **If The Interviewer Says This, Think This**
> 
> "Design a linked list from scratch, supporting get/insert/delete at arbitrary positions" points toward a doubly linked list with dummy sentinels at both ends and a size counter for closer-end selection.

### Interview Follow-up Questions

- Why use a DOUBLY (not singly) linked list here? Deletion at an arbitrary index needs access to the node's PREVIOUS neighbor to re-link around it; a singly linked list would require an extra walk just to find that previous node.
- How much does the "start from the closer end" optimization actually help? It roughly halves the WORST-CASE and average walk distance (from O(n) to O(n/2)), though the asymptotic complexity class remains O(n) either way.
- How would you extend this design to support an O(1) getFirst/getLast? Simply reading head.next.val or tail.prev.val directly gives O(1) access to both ends, already implicit in the current sentinel design.

### Pattern Connections

- A "design"-style problem applying the same doubly linked list mechanics (insertion, deletion, sentinel nodes) used implicitly throughout this category, now made fully explicit as the deliverable itself.

> **Complexity Summary**
> 
> Brute force: get O(1), insert/delete O(n) time; O(n) space.  
> Optimized (doubly linked list with sentinels): all operations O(min(index, size - index)) time; O(n) space.

---

## 12. Final Summary

- **Pattern:** Doubly linked list with dummy head/tail sentinels and a size counter
- **Core Idea:** Sentinels eliminate null-pointer special cases entirely; the size counter lets every indexed walk start from whichever end (head or tail) is closer
- **Time:** O(1) for head/tail operations; O(min(index, size - index)) for arbitrary-index operations
- **Space:** O(n)
- **Most Important Observation:** Choosing the closer end to walk from never changes correctness, only how quickly the target node is reached
- **Interview Difficulty:** Medium
- **One-line memory trick:** Dummy head  ...  dummy tail; walk from whichever end is closer, based on comparing index to size/2

---

# Practice in the code editor

## Problem

Design your implementation of the linked list. You can choose to use a singly or doubly linked list. A node in a singly linked list should have two attributes: val and next. val is the value of the current node, and next is a pointer/reference to the next node. If you want to use the doubly linked list, you will need one more attribute prev to indicate the previous node in the linked list. Assume all nodes in the linked list are 0 indexed.

Implement the MyLinkedList class:
- MyLinkedList() Initializes the MyLinkedList object.
- int get(int index) Get the value of the indexth node in the linked list. If the index is invalid, return -1.
- void addAtHead(int val) Add a node of value val before the first element of the linked list. After the insertion, the new node will be the first node of the linked list.
- void addAtTail(int val) Append a node of value val as the last element of the linked list.
- void addAtIndex(int index, int val) Add a node of value val before the indexth node in the linked list. If index equals the length of the linked list, the node will be appended to the end of the linked list. If index is greater than the length, the node will not be inserted.
- void deleteAtIndex(int index) Delete the indexth node in the linked list, if the index is valid.

An index is valid for get and deleteAtIndex when 0 <= index < length. Invalid calls change nothing.

Input format: the first line contains q, the number of operations. Each of the next q lines is one operation: get index, addAtHead val, addAtTail val, addAtIndex index val, or deleteAtIndex index.

Output format: for every get operation print the returned value on its own line, in order. The other operations print nothing.

## Examples

**Example 1**

```
Input:  operations = [addAtHead(1), addAtTail(3), addAtIndex(1, 2), get(1), deleteAtIndex(1), get(1)]
Output: [2,3]
```

addAtHead(1) gives 1, addAtTail(3) gives 1 -> 3, addAtIndex(1, 2) gives 1 -> 2 -> 3. get(1) returns 2. deleteAtIndex(1) gives 1 -> 3, and get(1) returns 3.
**Example 2**

```
Input:  operations = [addAtHead(7), addAtHead(2), addAtHead(1), addAtIndex(3, 0), deleteAtIndex(2), get(0), get(1), get(2)]
Output: [1,2,0]
```

Three addAtHead calls build 1 -> 2 -> 7. addAtIndex(3, 0) uses index 3 = length, so 0 is appended: 1 -> 2 -> 7 -> 0. deleteAtIndex(2) removes 7: 1 -> 2 -> 0. So get(0) = 1, get(1) = 2 and get(2) = 0.

## Constraints

- `0 <= index, val <= 1000`
- `Please do not use the built in LinkedList library.`
- `At most 2000 calls will be made to get, addAtHead, addAtTail, addAtIndex and deleteAtIndex.`

## Hints

<details><summary>Hint 1</summary>

Use a doubly linked list with dummy head AND tail sentinel nodes, plus a running size counter.

</details>

<details><summary>Hint 2</summary>

For any index-based operation, walk from whichever sentinel (head or tail) is closer to that index, comparing the index to size/2.

</details>

<details><summary>Hint 3</summary>

Insertion and deletion, once positioned at the correct node, are simple O(1) pointer re-links (prev.next / next.prev updates).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    cin.ignore();

    // Write your solution here.
    // Read q operation lines, each starting with one of: get, addAtHead,
    // addAtTail, addAtIndex, deleteAtIndex, followed by its integer
    // arguments. Implement a linked list supporting these operations, and
    // print one line of output for each "get" call (its return value),
    // nothing for the others.
    for (int i = 0; i < q; i++) {
        string line;
        getline(cin, line);
        // parse "line" into an operation name and its arguments here
    }

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = Integer.parseInt(sc.nextLine().trim());

        // Write your solution here.
        // Read q operation lines, each starting with one of: get, addAtHead,
        // addAtTail, addAtIndex, deleteAtIndex, followed by its integer
        // arguments. Implement a linked list supporting these operations, and
        // print one line of output for each "get" call (its return value),
        // nothing for the others.
        for (int i = 0; i < q; i++) {
            String line = sc.nextLine();
            // parse "line" into an operation name and its arguments here
        }
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Read q operation lines, each starting with one of: get, addAtHead,
    # addAtTail, addAtIndex, deleteAtIndex, followed by its integer
    # arguments. Implement a linked list supporting these operations, and
    # print one line of output for each "get" call (its return value),
    # nothing for the others.
    for _ in range(q):
        line = input().split()
        # parse "line" into an operation name and its arguments here


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Read q operation lines, each starting with one of: get, addAtHead,
// addAtTail, addAtIndex, deleteAtIndex, followed by its integer
// arguments. Implement a linked list supporting these operations, and
// print one line of output for each "get" call (its return value),
// nothing for the others.
for (let i = 0; i < q; i++) {
  const parts = data[1 + i].split(' ');
  // parse "parts" into an operation name and its arguments here
}

```

## Sample test cases

**Test 1**

Input:

```
6
addAtHead 1
addAtTail 3
addAtIndex 1 2
get 1
deleteAtIndex 1
get 1
```

Expected output:

```
2
3
```
**Test 2**

Input:

```
8
addAtHead 7
addAtHead 2
addAtHead 1
addAtIndex 3 0
deleteAtIndex 2
get 0
get 1
get 2
```

Expected output:

```
1
2
0
```

