# Insert Delete GetRandom O(1) - Duplicates allowed

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: design, hash table, array, randomized · Category: Data Structure Design

> Brute force to optimized: a plain list with linear removal versus an array plus a map of index sets with swap with last removal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/insert-delete-getrandom-o1-duplicates-allowed  
Code editor: https://algorithmxlr8.io/solve-dsa/insert-delete-getrandom-o1-duplicates-allowed

## 1. Problem Statement

**Problem Summary:** Design a multiset that supports insert, remove one occurrence, and getRandom, where getRandom returns each value with probability proportional to how many copies it has. Every operation must run in average O(1) time.

| Aspect | Detail |
|---|---|
| Operations | insert(val), remove(val), getRandom() |
| Returns | insert: true if val was absent; remove: true if val was present; getRandom: a random element |
| Key Insight | An array gives O(1) random access, and a map of index sets lets us find and delete any copy in O(1) by swapping it with the last element |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "getRandom with probability by count" | Store every copy in an array and pick a random index |
| "remove in O(1)" from an array | Swap the target with the last element, then pop |
| Duplicates allowed | Map each value to a set of indices, not a single index |

---

## 3. Understand the Problem

If every copy of every value sits in an array, picking a uniformly random index automatically returns a value with probability count / size, which is exactly what getRandom needs. Inserting is just an append. The hard part is removal: deleting from the middle of an array is O(n). The trick is to overwrite the slot we want to delete with the last element and then drop the last slot. To know where some copy of val is without searching, we keep a map from val to the set of indices that hold it, and we update the moved element's index set too.

> **Analogy: A Raffle Drum**
> 
> Every ticket in a raffle drum has a name on it, and a person with three tickets is three times as likely to win. Adding a ticket is easy. To pull out one specific ticket quickly, you keep a notebook of where each person's tickets are, take one of them out, and put the ticket from the top of the pile into the empty spot so the drum has no holes.

---

## 4. Understand with Examples

### Example: insert 1, insert 1, insert 2

The array is [1,1,2] and the map is {1: {0,1}, 2: {2}}. getRandom returns 1 with probability 2/3.

### Example: remove 1 from [1,1,2]

Take index 0 from the set of 1. Move the last element 2 into index 0, giving [2,1]. Update the map to {1: {1}, 2: {0}}.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Random index in an array of all copies gives the probability rule for free.  
>   
> Observation 2: Appending is O(1), but removing from the middle is O(n) unless we fill the hole with the last element.  
>   
> Observation 3: With duplicates, one value can live at many indices, so each value needs a set of indices.

Together, the array and the map of index sets make every operation average O(1).

---

## 6. Brute Force Solution

Keep a plain list of all values. insert appends and checks membership by scanning. remove scans for the value and deletes it. getRandom picks a random element of the list.

**python**

```python
import random


class RandomizedCollection:
    def __init__(self):
        self.nums = []

    def insert(self, val):
        fresh = val not in self.nums
        self.nums.append(val)
        return fresh

    def remove(self, val):
        if val in self.nums:
            self.nums.remove(val)
            return True
        return False

    def getRandom(self):
        return random.choice(self.nums)
```

**java**

```java
import java.util.*;

class RandomizedCollection {
    private final List<Integer> nums = new ArrayList<>();
    private final Random rand = new Random();

    public RandomizedCollection() {}

    public boolean insert(int val) {
        boolean fresh = !nums.contains(val);
        nums.add(val);
        return fresh;
    }

    public boolean remove(int val) {
        return nums.remove(Integer.valueOf(val));
    }

    public int getRandom() {
        return nums.get(rand.nextInt(nums.size()));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class RandomizedCollection {
    vector<int> nums;
public:
    RandomizedCollection() {}

    bool insert(int val) {
        bool fresh = find(nums.begin(), nums.end(), val) == nums.end();
        nums.push_back(val);
        return fresh;
    }

    bool remove(int val) {
        auto it = find(nums.begin(), nums.end(), val);
        if (it == nums.end()) return false;
        nums.erase(it);
        return true;
    }

    int getRandom() {
        return nums[rand() % nums.size()];
    }
};
```

### Why the code is written this way

- Every copy is stored, so a random element follows the count based probability.
- Membership checks scan the whole list.
- Deleting from the middle shifts every later element one step left.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** insert O(n), remove O(n), getRandom O(1).  
> **Space:** O(n).

**Limitation:** insert and remove scan the list, which is too slow for 2 * 10^5 calls. We need to find a copy of val, and delete it, without scanning or shifting.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Add a map pos from each value to the set of indices where it appears in the array. insert: record the new index in pos[val] and append. remove: take any index i from pos[val], let last be the final element of the array, write last into slot i, add i to pos[last], remove the old last index from pos[last], and pop the array. If pos[val] becomes empty, delete the key. getRandom stays a random index. The order of the updates matters when val and last are the same value, so we add i before removing the last index.

Swap with last plus a map of index sets gives average O(1) for every operation.

---

## 9. Optimized Solution

### Dry run for insert 1, insert 1, insert 2, remove 1

| Operation | Array | pos | Returns |
|---|---|---|---|
| insert 1 | [1] | {1: {0}} | true |
| insert 1 | [1,1] | {1: {0,1}} | false |
| insert 2 | [1,1,2] | {1: {0,1}, 2: {2}} | true |
| remove 1 (take index 0, move 2 there) | [2,1] | {1: {1}, 2: {0}} | true |

**python**

```python
import random
from collections import defaultdict


class RandomizedCollection:
    def __init__(self):
        self.nums = []
        self.pos = defaultdict(set)

    def insert(self, val):
        fresh = not self.pos[val]
        self.pos[val].add(len(self.nums))
        self.nums.append(val)
        return fresh

    def remove(self, val):
        if not self.pos[val]:
            return False
        i = self.pos[val].pop()
        last = self.nums[-1]
        self.nums[i] = last
        self.pos[last].add(i)
        self.pos[last].discard(len(self.nums) - 1)
        self.nums.pop()
        return True

    def getRandom(self):
        return random.choice(self.nums)
```

**java**

```java
import java.util.*;

class RandomizedCollection {
    private final List<Integer> nums = new ArrayList<>();
    private final Map<Integer, Set<Integer>> pos = new HashMap<>();
    private final Random rand = new Random();

    public RandomizedCollection() {}

    public boolean insert(int val) {
        Set<Integer> set = pos.computeIfAbsent(val, k -> new HashSet<>());
        boolean fresh = set.isEmpty();
        set.add(nums.size());
        nums.add(val);
        return fresh;
    }

    public boolean remove(int val) {
        Set<Integer> set = pos.get(val);
        if (set == null || set.isEmpty()) return false;
        int i = set.iterator().next();
        set.remove(i);
        int lastIndex = nums.size() - 1;
        int last = nums.get(lastIndex);
        nums.set(i, last);
        pos.get(last).add(i);
        pos.get(last).remove(lastIndex);
        nums.remove(lastIndex);
        return true;
    }

    public int getRandom() {
        return nums.get(rand.nextInt(nums.size()));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class RandomizedCollection {
    vector<int> nums;
    unordered_map<int, unordered_set<int>> pos;
public:
    RandomizedCollection() {}

    bool insert(int val) {
        bool fresh = pos[val].empty();
        pos[val].insert(nums.size());
        nums.push_back(val);
        return fresh;
    }

    bool remove(int val) {
        if (pos[val].empty()) return false;
        int i = *pos[val].begin();
        pos[val].erase(i);
        int lastIndex = nums.size() - 1;
        int last = nums[lastIndex];
        nums[i] = last;
        pos[last].insert(i);
        pos[last].erase(lastIndex);
        nums.pop_back();
        return true;
    }

    int getRandom() {
        return nums[rand() % nums.size()];
    }
};
```

### Why This Works

The array always holds exactly the multiset, one slot per copy, so a uniform random index returns value x with probability count(x) / size. pos[v] always holds exactly the indices of v: insert adds the new index, and remove deletes index i from pos[val], then the element moved from the last slot gets index i and loses its old index. Adding i before removing the old last index keeps this right even when val equals last (including when i is the last index).

> **Time and Space Complexity**
> 
> **Time:** Average O(1) for insert, remove and getRandom.  
> **Space:** O(n) for the array and the index sets.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain list | insert O(n), remove O(n), getRandom O(1) | O(n) | Explain it, then point at the scans. |
| Array + map of index sets | O(1) average for all | O(n) | Recommended. |
| Map of counts only | insert, remove O(1), getRandom O(k) | O(k) | getRandom would need a weighted scan over distinct values. |

---

## 11. Key Takeaways

Random access needs an array; fast deletion from an array needs swap with last; finding what to delete needs a map. With duplicates, the map stores a set of indices per value.

### Common Mistakes

- Removing the old last index before adding i, which breaks when val equals the last element.
- Storing one index per value, which loses copies when duplicates exist.
- Returning true from insert based on the old size instead of whether val was already present.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Removing the only element | i is the last index; the array becomes empty. |
| Removing a value that is not present | Return false and change nothing. |
| Many copies of the same value | Each copy has its own index in the set. |

### Interview Tips

Walk through remove when the value being removed is also the last element. Interviewers often ask exactly this case.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"no duplicates"**, think: Insert Delete GetRandom O(1), where the map stores a single index per value.

### Interview Follow-up Questions

- How does the design change if duplicates are not allowed?
- How would you support getRandom weighted by a custom weight per value?
- Why does a map of counts alone fail the O(1) getRandom requirement?

### Pattern Connections

- Insert Delete GetRandom O(1) (single index per value).
- Random Pick with Weight (weighted randomness with prefix sums).
- LRU Cache (map plus a linear structure for O(1) updates).

> **Complexity Summary**
> 
> The list version needs O(n) scans; the array plus index set map gives average O(1) for every operation.

---

## 12. Final Summary

- **Pattern:** array + hash map design.
- **getRandom:** random index into the array of all copies.
- **remove:** move the last element into the hole, fix both index sets.
- **Time:** O(1) average per call.

---

# Practice in the code editor

## Problem

RandomizedCollection is a data structure that contains a collection of numbers, possibly duplicates (i.e., a multiset). It should support inserting and removing specific elements and also reporting a random element.

Implement the RandomizedCollection class:
- RandomizedCollection() Initializes the empty RandomizedCollection object.
- bool insert(int val) Inserts an item val into the multiset, even if the item is already present. Returns true if the item is not present, false otherwise.
- bool remove(int val) Removes an item val from the multiset if present. Returns true if the item is present, false otherwise. Note that if val has multiple occurrences in the multiset, we only remove one of them.
- int getRandom() Returns a random element from the current multiset of elements. The probability of each element being returned is linearly related to the number of the same values the multiset contains.

You must implement the functions of the class such that each function works on average O(1) time complexity.

Note: The test cases are generated such that getRandom will only be called if there is at least one item in the RandomizedCollection.

On this website a random result cannot be checked exactly, so getRandom is replaced by a query "prob x": print the probability that getRandom would return x right now, as a reduced fraction a/b. Print just a when b is 1 (so 1 means certain), and 0 when x is not in the collection. A correct multiset gives exactly these probabilities, because getRandom must return x with probability count(x) / size.

Input format: the first line is q, the number of operations. Each of the next q lines is one operation: "RandomizedCollection" (always first), "insert x", "remove x" or "prob x". prob is only asked when the collection is not empty.

Output format: q lines, one per operation: null for RandomizedCollection, true or false for insert and remove, and the reduced fraction for prob.

## Examples

**Example 1**

```
Input:  ["RandomizedCollection", "insert", "insert", "insert", "prob", "remove", "prob"]
[[], [1], [1], [2], [1], [1], [1]]
Output: [null, true, false, true, 2/3, true, 1/2]
```

insert(1) returns true because the collection did not contain 1. insert(1) returns false because 1 is already there; the collection is now [1,1]. insert(2) returns true; the collection is [1,1,2]. getRandom would return 1 with probability 2/3. remove(1) returns true and removes one 1, leaving [1,2]. Now getRandom returns 1 with probability 1/2.
**Example 2**

```
Input:  ["RandomizedCollection", "insert", "remove", "remove", "insert", "prob", "prob"]
[[], [4], [4], [4], [4], [4], [5]]
Output: [null, true, true, false, true, 1, 0]
```

After insert(4) and remove(4) the collection is empty, so the second remove(4) returns false. insert(4) then returns true again. The only element is 4, so prob 4 is 1 and prob 5 is 0.

## Constraints

- `-2^31 <= val <= 2^31 - 1`
- `At most 2 * 10^5 calls in total will be made to insert, remove, and getRandom.`
- `There will be at least one element in the data structure when getRandom is called.`

## Hints

<details><summary>Hint 1</summary>

Keep all values in an array so a random index gives a random element with the right probability.

</details>

<details><summary>Hint 2</summary>

Keep a map from each value to the set of indices where it appears in the array.

</details>

<details><summary>Hint 3</summary>

To remove in O(1), move the last array element into the removed slot and fix both index sets.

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
7
RandomizedCollection
insert 1
insert 1
insert 2
prob 1
remove 1
prob 1
```

Expected output:

```
null
true
false
true
2/3
true
1/2
```
**Test 2**

Input:

```
7
RandomizedCollection
insert 4
remove 4
remove 4
insert 4
prob 4
prob 5
```

Expected output:

```
null
true
true
false
true
1
0
```

