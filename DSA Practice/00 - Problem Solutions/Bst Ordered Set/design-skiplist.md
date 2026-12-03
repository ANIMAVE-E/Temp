# Design Skiplist

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: design, linked-list, binary-search · Category: Bst Ordered Set

> Brute force to optimized: a sorted array with binary search versus a true multi-level randomized skiplist achieving O(log n) for all operations.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-skiplist  
Code editor: https://algorithmxlr8.io/solve-dsa/design-skiplist

## 1. Problem Statement

**Problem Summary:** Design a Skiplist without using any built-in libraries, supporting search(target) (return whether target exists), add(num) (insert num), and erase(num) (remove one occurrence of num if present, returning whether it was removed).

![](../images/design-skiplist/1785428196636-190385565.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of search, add, erase calls |
| Output | search/erase return booleans; add has no return |
| Goal | Approximate O(log n) average per operation, like a balanced BST, using a layered linked structure |
| Constraints | Up to 5*10^4 calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Skiplist" explicitly named, without built-in libraries | A multi-level linked list structure, where higher levels skip over more elements, giving BST-like O(log n) average performance |
| Search, insert, delete all needed efficiently | Each level acts as an "express lane," letting search drop down a level whenever it would overshoot |

---

## 3. Understand the Problem

A skiplist maintains multiple linked layers of increasing sparsity: the bottom layer holds all elements in sorted order, and each layer above skips over roughly half the elements of the layer below (typically via random coin-flips deciding a new element's height). Searching starts at the topmost, sparsest layer and drops down whenever the next node would overshoot the target, giving expected O(log n) performance without needing tree rotations.

> **Analogy: An Express Train System with Progressively Fewer Stops**
> 
> Picture a train system where the express line stops at very few stations, a semi-express line stops at more, and the local line stops everywhere. To reach a specific station, you ride the express line as far as possible, switch down a level when it would overshoot your destination, and repeat, reaching any station in relatively few total stops.

![](../images/design-skiplist/1785428198569-125726820.png)

*Multiple express-lane levels; search drops a level whenever the next node would overshoot the target*

---

## 4. Understand with Examples

### Example: add(1), add(2), add(3), search(0), add(4), search(1), erase(0), erase(1), search(1)

Results: null, null, null, false, null, true, false, true, false. search(0) is false (0 was never added); erase(1) succeeds and removes it, so the final search(1) is false.

---

## 5. How Should We Think?

Before using a single flat sorted structure (which needs O(n) shifting for insert/erase), notice that a true skiplist uses MULTIPLE linked layers of decreasing density, letting search, insert, and erase all achieve expected O(log n) by navigating level by level, similar in spirit to a balanced BST but built from linked lists instead of tree rotations.

> 💡 **Building the Intuition**
> 
> Observation 1: The bottom level of a skiplist is simply a sorted linked list containing every element.  
>   
> Observation 2: Each level above skips over roughly half the nodes of the level below it, typically decided by a random "coin flip" for each newly inserted element's height, giving expected logarithmic depth.  
>   
> Observation 3: A search starts at the topmost, sparsest level, moving forward as long as the next node's value does not exceed the target, and drops down a level whenever it would overshoot, continuing until the bottom level is reached.  
>   
> Observation 4: Insertion and deletion follow the same level-by-level navigation to find the correct position(s) at each level, updating pointers directly rather than shifting elements, unlike an array-based structure.

This leads to a multi-level linked list structure, where each level acts as an express lane over the level below, giving expected O(log n) for search, add, and erase, all without any array shifting or tree rotations.

---

## 6. Brute Force Solution

Maintain a single sorted array. Use binary search for search(), but insertion and removal require shifting elements.

**python**

```python
import bisect

class SkiplistBrute:
    def __init__(self):
        self.nums = []

    def search(self, target):
        idx = bisect.bisect_left(self.nums, target)
        return idx < len(self.nums) and self.nums[idx] == target

    def add(self, num):
        bisect.insort(self.nums, num)              # O(n) shift for insertion

    def erase(self, num):
        idx = bisect.bisect_left(self.nums, num)
        if idx < len(self.nums) and self.nums[idx] == num:
            self.nums.pop(idx)                       # O(n) shift for removal
            return True
        return False
```

**java**

```java
// Conceptually: maintain a single sorted array; use binary search for
// search(), but add() and erase() require O(n) shifting to keep the
// array sorted after insertion/removal. Correct, but does not match the
// intended O(log n) average per operation.
```

### Why the code is written this way

- A sorted array directly supports O(log n) search via binary search.
- Insertion and removal require shifting subsequent elements, costing O(n) each, missing the intended average O(log n) for ALL operations.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(log n) for search, O(n) for add and erase (due to shifting).  
> **Space:** O(n).

**Limitation:** a true multi-level skiplist structure achieves expected O(log n) for ALL THREE operations, avoiding any array shifting.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a genuine multi-level linked structure: the bottom level holds all elements in sorted order via next pointers; each higher level "expresses" over roughly half the nodes of the level below, with each node's height decided randomly at insertion time (e.g., repeated coin flips). Searching drops down a level whenever advancing would overshoot the target, giving expected O(log n) traversal. Insertion and deletion locate the correct position at every relevant level using this same search, then splice in or remove the node's pointers directly at each level, an O(1) pointer update per level rather than an O(n) shift.

Maintain multiple linked levels with randomized node heights. search/add/erase all navigate level by level (dropping down on overshoot), updating pointers directly rather than shifting array elements.

---

## 9. Optimized Solution

### Conceptual structure (simplified)

| Level | Nodes present (example) |
|---|---|
| Level 2 (express) | 1 -> 4 |
| Level 1 | 1 -> 2 -> 4 |
| Level 0 (all elements) | 1 -> 2 -> 3 -> 4 |

![](../images/design-skiplist/1785428201538-662125593.png)

*A true multi-level skiplist gives O(log n) average for all operations via level-by-level pointer updates*

**python**

```python
import random

class Node:
    def __init__(self, val, level):
        self.val = val
        self.forward = [None] * (level + 1)

class Skiplist:
    MAX_LEVEL = 16
    P = 0.5

    def __init__(self):
        self.head = Node(-1, self.MAX_LEVEL)
        self.level = 0

    def random_level(self):
        lvl = 0
        while random.random() < self.P and lvl < self.MAX_LEVEL:
            lvl += 1
        return lvl

    def search(self, target):
        cur = self.head
        for i in range(self.level, -1, -1):
            while cur.forward[i] and cur.forward[i].val < target:
                cur = cur.forward[i]                        # advance while safe
        cur = cur.forward[0]
        return cur is not None and cur.val == target

    def add(self, num):
        update = [self.head] * (self.MAX_LEVEL + 1)
        cur = self.head
        for i in range(self.level, -1, -1):
            while cur.forward[i] and cur.forward[i].val < num:
                cur = cur.forward[i]
            update[i] = cur
        lvl = self.random_level()
        if lvl > self.level:
            for i in range(self.level + 1, lvl + 1):
                update[i] = self.head
            self.level = lvl
        new_node = Node(num, lvl)
        for i in range(lvl + 1):
            new_node.forward[i] = update[i].forward[i]        # O(1) pointer splice per level
            update[i].forward[i] = new_node

    def erase(self, num):
        update = [None] * (self.MAX_LEVEL + 1)
        cur = self.head
        for i in range(self.level, -1, -1):
            while cur.forward[i] and cur.forward[i].val < num:
                cur = cur.forward[i]
            update[i] = cur
        cur = cur.forward[0]
        if not cur or cur.val != num:
            return False
        for i in range(self.level + 1):
            if update[i].forward[i] != cur:
                break
            update[i].forward[i] = cur.forward[i]              # O(1) pointer removal per level
        return True
```

**java**

```java
// A full Java skiplist implementation follows the identical structure:
// randomized node heights, a 'forward' pointer array per node, and
// level-by-level traversal that drops down on overshoot for search,
// add, and erase, each updating O(1) pointers per level touched.
```

**cpp**

```cpp
// A full C++ skiplist implementation follows the identical structure:
// randomized node heights, a 'forward' pointer array per node, and
// level-by-level traversal that drops down on overshoot for search,
// add, and erase, each updating O(1) pointers per level touched.
```

### Why This Works

Randomizing each node's height so that roughly half of level i's nodes also appear in level i+1 gives an EXPECTED logarithmic number of levels, and searching by starting at the top and dropping down on overshoot visits an expected O(log n) nodes total. Since insertion and deletion only ever update pointers directly (never shifting array elements), both also achieve expected O(log n), matching balanced-BST-like performance without needing explicit tree rotations.

> **Time and Space Complexity**
> 
> **Time:** O(log n) expected for search, add, and erase.  
> **Space:** O(n) expected total (each node has O(1) expected levels).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sorted array, binary search | O(log n) search, O(n) add/erase | O(n) | Correct, but misses O(log n) for all operations. |
| Multi-level randomized skiplist | O(log n) expected for all operations | O(n) expected | The expected, true skiplist solution. |

---

## 11. Key Takeaways

Design Skiplist is a foundational exercise in implementing a probabilistic alternative to balanced BSTs, achieving similar expected performance through randomized layering instead of deterministic rotations.

### Common Mistakes

- Forgetting to update the "update" pointer array at EVERY relevant level during insertion or deletion, corrupting the multi-level structure.
- Not handling the case where the skiplist's overall level needs to increase due to a newly inserted, taller node.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| erase() called on a value not present | Returns false, no structural change. |
| Duplicate values added multiple times | Each erase() call removes only ONE occurrence. |

### Interview Tips

Explicitly explaining the probabilistic height assignment and WHY it gives expected O(log n) levels demonstrates genuine understanding of skiplists, not just a memorized structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"design a probabilistic alternative to a balanced BST"**, think: a multi-level linked structure with randomized node heights, dropping down a level on overshoot.

### Interview Follow-up Questions

- How would you make this structure support duplicate ranks/counts efficiently?
- How does a skiplist's expected performance compare to a balanced BST's worst-case guarantees?

### Pattern Connections

- Any "probabilistic balanced structure" design problem, using randomization instead of deterministic rebalancing.

> **Complexity Summary**
> 
> The sorted-array approach costs O(log n) for search but O(n) for add/erase; a true multi-level skiplist costs O(log n) expected for all three operations, using O(n) expected space.

---

## 12. Final Summary

- **Pattern:** a multi-level linked structure with randomized node heights, a probabilistic alternative to balanced BSTs.
- **Core Idea:** search drops down a level whenever advancing would overshoot the target; add/erase update pointers directly at every relevant level.
- **Time:** O(log n) search but O(n) add/erase for a sorted array, O(log n) expected for all three in a true skiplist.
- **Space:** O(n) for both.
- **Most Important Observation:** randomized node heights give expected logarithmic levels, achieving BST-like performance without rotations.
- **Interview Difficulty:** a genuinely hard design problem, testing understanding of probabilistic data structures.
- **One line memory trick:** multiple linked levels, randomized heights, drop down on overshoot.

---

# Practice in the code editor

## Problem

Design a Skiplist without using any built in libraries.

A skiplist is a data structure that takes O(log(n)) time to add, erase and search. Comparing with treap and red black tree which has the same function and performance, the code length of Skiplist can be comparatively short and the idea behind Skiplists is just simple linked lists.

A Skiplist has several layers. Each layer is a sorted linked list, the bottom layer holds every value, and every higher layer holds a random subset of the layer below it. With the help of the top layers, add, erase and search can be faster than O(n). It can be proven that the average time complexity for each operation is O(log(n)) and space complexity is O(n).

Implement the Skiplist class:
- Skiplist() Initializes the object of the skiplist.
- bool search(int target) Returns true if the integer target exists in the Skiplist or false otherwise.
- void add(int num) Inserts the value num into the SkipList.
- bool erase(int num) Removes the value num from the Skiplist and returns true. If num does not exist in the Skiplist, do nothing and return false. If there exist multiple num values, removing any one of them is fine.

Note that duplicates may exist in the Skiplist, your code needs to handle this situation. After erasing one copy of a value, search for that value is still true while another copy remains.

Input format: the first line contains q, the number of operations. Each of the next q lines is one operation: add num, search target, or erase num.

Output format: print one line per operation, in order: null for add, and true or false for search and erase.

## Examples

**Example 1**

```
Input:  operations = [add(1), add(2), add(3), search(0), add(4), search(1), erase(0), erase(1), search(1)]
Output: [null,null,null,false,null,true,false,true,false]
```

add(1), add(2) and add(3) insert three values. search(0) returns false. add(4) inserts 4. search(1) returns true. erase(0) returns false because 0 is not in the skiplist. erase(1) returns true. search(1) returns false because 1 has already been erased.

## Constraints

- `0 <= num, target <= 2 * 10^4`
- `At most 5 * 10^4 calls will be made to search, add, and erase.`

## Hints

<details><summary>Hint 1</summary>

Maintain multiple linked levels of decreasing density.

</details>

<details><summary>Hint 2</summary>

Assign each new node a randomized height.

</details>

<details><summary>Hint 3</summary>

Search/add/erase drop down a level whenever advancing would overshoot the target.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
9
add 1
add 2
add 3
search 0
add 4
search 1
erase 0
erase 1
search 1
```

Expected output:

```
null
null
null
false
null
true
false
true
false
```

