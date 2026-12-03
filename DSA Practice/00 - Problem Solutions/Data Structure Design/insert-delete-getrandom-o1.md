# Insert Delete GetRandom O(1)

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: design, array, hash-table, randomization · Category: Data Structure Design

> Brute force to optimized: a plain array with linear-scan insert/remove versus an array plus hash map using the swap-with-last-element removal trick.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/insert-delete-getrandom-o1  
Code editor: https://algorithmxlr8.io/solve-dsa/insert-delete-getrandom-o1

## 1. Problem Statement

**Problem Summary:** Design a data structure supporting insert(val) (insert if not present, return whether it was added), remove(val) (remove if present, return whether it was removed), and getRandom() (return a random element from the current elements, each with equal probability), all in average O(1) time.

![](../images/insert-delete-getrandom-o1/1785418035056-434440034.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of insert, remove, and getRandom calls |
| Output | insert/remove return true/false; getRandom returns a uniformly random current element |
| Goal | All three operations in average O(1) time |
| Constraints | -2^31 <= val <= 2^31 - 1, up to 2*10^5 calls, getRandom only called when non-empty |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Uniformly random element in O(1)" | A plain array is required, since only arrays support O(1) random-index access |
| "O(1) insert AND remove of arbitrary values, alongside array-based random access" | Combine an array with a hash map (value to its index), and use the "swap with the last element" trick to make removal O(1) too |

---

## 3. Understand the Problem

getRandom() needing true O(1) uniform access essentially forces the use of a plain array (since a hash set alone has no notion of "index" to pick randomly from). The challenge is then making remove(val) also O(1), even though removing from the MIDDLE of an array is normally O(n) due to the need to shift subsequent elements.

> **Analogy: A Numbered Raffle Box With a Seating Chart**
> 
> Picture a raffle box represented as a numbered list of tickets (for O(1) random draws by ticket number), plus a seating chart telling you exactly which ticket number holds any given name (for O(1) lookup). To remove a ticket without leaving a gap (which would break random draws), you swap it with the LAST ticket in the box before removing the end, keeping the box gapless.

![](../images/insert-delete-getrandom-o1/1785418036986-516043143.png)

*Removing a middle array element is normally O(n); swapping it with the last element first makes it O(1)*

---

## 4. Understand with Examples

### Example: insert(1), remove(2), insert(2), getRandom(), remove(1), insert(2), getRandom()

| Call | Result | Explanation |
|---|---|---|
| insert(1) | true | 1 was not present, added |
| remove(2) | false | 2 was never present |
| insert(2) | true | 2 added, set is now {1,2} |
| getRandom() | 1 | Some element from {1,2}, chosen uniformly |
| remove(1) | true | 1 removed, set is now {2} |
| insert(2) | false | 2 already present, not re-added |
| getRandom() | 2 | Must be 2, the only element left |

---

## 5. How Should We Think?

Before trying to remove elements from an array in place (which normally requires shifting), notice that when the ORDER of elements does not matter (only membership and uniform random access do), a removed element can simply be swapped with the LAST element in the array before popping the array's end, avoiding any shifting entirely.

> 💡 **Building the Intuition**
> 
> Observation 1: getRandom() needing true uniform O(1) access essentially requires a plain array as the underlying storage, since only arrays support direct indexed access.  
>   
> Observation 2: A hash map from value to its current index in the array gives O(1) lookup, letting insert() check for duplicates and remove() locate a value's position instantly.  
>   
> Observation 3: Removing an arbitrary array element normally requires shifting everything after it, but since element ORDER within the array does not matter here (only membership and uniform access do), the element to remove can instead be swapped with the array's LAST element, and then the array's last slot can simply be popped off, an O(1) operation.  
>   
> Observation 4: After this swap, the hash map must be updated too: the value that was moved into the removed element's old slot needs its index entry updated to reflect its new position.

This leads to combining an array (for O(1) getRandom) with a hash map from value to index (for O(1) lookup), and removing an element by swapping it with the array's last element before popping, updating the hash map accordingly.

---

## 6. Brute Force Solution

Use a plain array. insert() scans to check for duplicates before appending; remove() scans to find the value, then removes it by shifting all subsequent elements left.

### Step by step algorithm

- insert(val): scan the array for val; if not present, append it.
- remove(val): scan the array for val; if found, remove it by shifting all later elements one position left.
- getRandom(): pick a uniformly random valid index and return that element.

**python**

```python
import random

class RandomizedSetBrute:
    def __init__(self):
        self.arr = []

    def insert(self, val):
        if val in self.arr:                      # linear scan for duplicates
            return False
        self.arr.append(val)
        return True

    def remove(self, val):
        if val not in self.arr:
            return False
        self.arr.remove(val)                        # linear scan + O(n) shift
        return True

    def get_random(self):
        return random.choice(self.arr)
```

**java**

```java
import java.util.*;

class RandomizedSetBrute {
    List<Integer> arr = new ArrayList<>();
    Random rand = new Random();

    boolean insert(int val) {
        if (arr.contains(val)) return false;         // linear scan for duplicates
        arr.add(val);
        return true;
    }

    boolean remove(int val) {
        return arr.remove(Integer.valueOf(val));       // linear scan + O(n) shift
    }

    int getRandom() {
        return arr.get(rand.nextInt(arr.size()));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class RandomizedSetBrute {
public:
    vector<int> arr;

    bool insert(int val) {
        if (find(arr.begin(), arr.end(), val) != arr.end()) return false;  // linear scan
        arr.push_back(val);
        return true;
    }

    bool remove(int val) {
        auto it = find(arr.begin(), arr.end(), val);
        if (it == arr.end()) return false;
        arr.erase(it);                                    // linear scan + O(n) shift
        return true;
    }

    int getRandom() {
        return arr[rand() % arr.size()];
    }
};
```

### Why the code is written this way

- A plain array directly supports getRandom() in O(1), but insert() and remove() both need a linear scan to check membership, and remove() additionally shifts elements.
- This costs O(n) for insert and remove, too slow for up to 2*10^5 calls.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) for insert and remove (scan, plus shifting for remove), O(1) for getRandom.  
> **Space:** O(n).

**Limitation:** adding a hash map for O(1) lookup, and using the swap-with-last-element trick for O(1) removal, brings insert and remove down to O(1) as well.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the hash map matters: a hash map from value to its current array index turns both "does val exist" (for insert) and "where is val" (for remove) into O(1) lookups, instead of O(n) scans.  
>   
> Why swapping with the last element matters: since the array's element ORDER is irrelevant here (only membership and random access matter), removing an element does not need to preserve position; swapping it with the array's LAST element (moving that last element into the removed slot) and then popping the array's end avoids any shifting entirely.  
>   
> Keeping the hash map consistent: after the swap, the value that got moved into the removed element's old slot needs its hash map entry updated to point to its NEW index; the removed value's hash map entry is deleted entirely.  
>   
> The core idea: array plus hash map (value to index), with removal implemented via swap-with-last-element instead of shifting.

Maintain an array and a hash map from value to index. insert() checks the map, appends to the array, and records the new index. remove() looks up the index via the map, swaps that slot with the array's last element (updating the moved element's map entry), pops the array's end, and deletes the removed value's map entry.

---

## 9. Optimized Solution

### Dry run for insert(1), insert(2), insert(3), remove(2)

| Step | Array | Map |
|---|---|---|
| insert(1) | [1] | {1:0} |
| insert(2) | [1,2] | {1:0, 2:1} |
| insert(3) | [1,2,3] | {1:0, 2:1, 3:2} |
| remove(2) | swap index1 with last(3): [1,3]; pop end | {1:0, 3:1} (2 deleted) |

![](../images/insert-delete-getrandom-o1/1785418040180-7679690.png)

*Array plus hash map; remove swaps the target with the last element, then pops*

**python**

```python
import random

class RandomizedSet:
    def __init__(self):
        self.arr = []
        self.idx = {}                                # value -> index in arr

    def insert(self, val):
        if val in self.idx:
            return False
        self.idx[val] = len(self.arr)
        self.arr.append(val)
        return True

    def remove(self, val):
        if val not in self.idx:
            return False
        i = self.idx[val]
        last = self.arr[-1]
        self.arr[i] = last                            # move last element into the removed slot
        self.idx[last] = i
        self.arr.pop()                                  # O(1) pop from the end
        del self.idx[val]
        return True

    def get_random(self):
        return random.choice(self.arr)
```

**java**

```java
import java.util.*;

class RandomizedSet {
    List<Integer> arr = new ArrayList<>();
    Map<Integer, Integer> idx = new HashMap<>();       // value -> index in arr
    Random rand = new Random();

    boolean insert(int val) {
        if (idx.containsKey(val)) return false;
        idx.put(val, arr.size());
        arr.add(val);
        return true;
    }

    boolean remove(int val) {
        if (!idx.containsKey(val)) return false;
        int i = idx.get(val);
        int last = arr.get(arr.size() - 1);
        arr.set(i, last);                                  // move last element into the removed slot
        idx.put(last, i);
        arr.remove(arr.size() - 1);                          // O(1) pop from the end
        idx.remove(val);
        return true;
    }

    int getRandom() {
        return arr.get(rand.nextInt(arr.size()));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class RandomizedSet {
public:
    vector<int> arr;
    unordered_map<int, int> idx;                          // value -> index in arr

    bool insert(int val) {
        if (idx.count(val)) return false;
        idx[val] = arr.size();
        arr.push_back(val);
        return true;
    }

    bool remove(int val) {
        if (!idx.count(val)) return false;
        int i = idx[val];
        int last = arr.back();
        arr[i] = last;                                       // move last element into the removed slot
        idx[last] = i;
        arr.pop_back();                                       // O(1) pop from the end
        idx.erase(val);
        return true;
    }

    int getRandom() {
        return arr[rand() % arr.size()];
    }
};
```

### Why This Works

The hash map gives O(1) existence checks and index lookups, replacing linear scans entirely. Since the array's element order is never semantically meaningful (only membership and uniform random access matter), swapping the element being removed with the array's last element, then popping the array's end, achieves removal without any shifting: the moved element simply needs its hash map entry updated to its new index, and the removed value's entry is deleted. getRandom() remains a simple O(1) random-index array access throughout.

> **Time and Space Complexity**
> 
> **Time:** O(1) average for insert, remove, and getRandom.  
> **Space:** O(n) for the array and hash map.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain array, linear scan, shift on remove | O(n) for insert/remove, O(1) for getRandom | O(n) | Correct, but too slow for up to 2*10^5 calls. |
| Array + hash map, swap-with-last removal | O(1) average for all three | O(n) | The expected, standard solution. |

---

## 11. Key Takeaways

Insert Delete GetRandom O(1) is the canonical example of the "swap with the last element, then pop" trick for achieving O(1) array removal when element order does not matter, combined with a hash map for O(1) lookup.

### Common Mistakes

- Forgetting to update the hash map entry for the element that got moved into the removed slot, leaving a stale index.
- Trying to remove by shifting elements (the natural but O(n) approach), missing the swap-with-last trick entirely.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| remove(val) where val is the LAST element in the array | The swap is effectively a no-op (swapping an element with itself), and popping still works correctly. |
| insert(val) for a val already present | Returns false, and the array/map remain unchanged. |

### Interview Tips

Explicitly stating "since order doesn't matter, swap-and-pop gives O(1) removal instead of shifting" is the key insight to lead with, since it is the non-obvious trick that makes this problem tractable.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"O(1) random access AND O(1) arbitrary removal"**, think: array plus hash map (value to index), remove via swap-with-last-element.

### Interview Follow-up Questions

- How would you support duplicate values (Insert Delete GetRandom O(1) - Duplicates allowed), where multiple indices can map to the same value?
- How would you make getRandom() weighted by some property instead of uniform?

### Pattern Connections

- Any "O(1) removal from an unordered collection" problem, solvable via the swap-with-last-element trick.
- Randomized data structure design problems generally, often combining an array (for random access) with a hash map (for lookup).

> **Complexity Summary**
> 
> The plain-array approach costs O(n) for insert/remove; the array-plus-hash-map approach with swap-and-pop removal costs O(1) average for all three operations, both using O(n) space.

---

## 12. Final Summary

- **Pattern:** array (for O(1) random access) combined with a hash map (value to index) for O(1) lookup, using swap-with-last-element for O(1) removal.
- **Core Idea:** insert appends and records the index; remove swaps the target with the last array element (updating its map entry) then pops the end.
- **Time:** O(n) for insert/remove in the plain-array approach, O(1) average for all three in the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** since order does not matter, removal can avoid shifting entirely via the swap-with-last-element trick.
- **Interview Difficulty:** a well-known, clever combination of a hash map and an array, testing awareness of the swap-and-pop technique.
- **One line memory trick:** array plus index map; remove by swapping with the last element, then popping.

---

# Practice in the code editor

## Problem

Implement the RandomizedSet class:
- RandomizedSet() initializes the RandomizedSet object.
- bool insert(int val) inserts an item val into the set if not present. Returns true if the item was not present, false otherwise.
- bool remove(int val) removes an item val from the set if present. Returns true if the item was present, false otherwise.
- int getRandom() returns a random element from the current set of elements (it's guaranteed that at least one element exists when this method is called). Each element must have the same probability of being returned.

You must implement the functions of the class such that each function works in average O(1) time complexity.

Because a judge cannot check real randomness, this version makes getRandom deterministic. Keep the elements in an array (together with a map from value to its index):
- insert appends the new value to the end of the array.
- remove moves the last element of the array into the slot of the removed value and then deletes the last slot (if the removed value is already last, it is simply deleted).
- getRandom returns array[c mod size], where size is the current number of elements and c is the number of getRandom calls made before this one (c is 0 for the first call, 1 for the second call, and so on).

Input format: the first line contains an integer q, the number of operations. Each of the next q lines contains one operation: insert v, remove v or getRandom.

Output format: print one line for every operation, in order. insert and remove print true or false, and getRandom prints the returned value.

## Examples

**Example 1**

```
Input:  ["insert 1","remove 2","insert 2","getRandom","remove 1","insert 2","getRandom"]
Output: [true,false,true,1,true,false,2]
```

insert(1) is true and the array is [1].
remove(2) is false because 2 is not present.
insert(2) is true and the array is [1, 2].
getRandom() is the first call (c = 0), so it returns array[0 mod 2] = 1.
remove(1) is true: the last element 2 moves into slot 0 and the array is [2].
insert(2) is false because 2 is already present.
getRandom() is the second call (c = 1), so it returns array[1 mod 1] = array[0] = 2.

## Constraints

- `-2^31 <= val <= 2^31 - 1`
- `At most 2 * 10^5 calls will be made to insert, remove and getRandom`
- `There will be at least one element in the data structure when getRandom is called`

## Hints

<details><summary>Hint 1</summary>

Maintain an array plus a hash map from value to its index in the array.

</details>

<details><summary>Hint 2</summary>

insert: check the map, then append and record the new index.

</details>

<details><summary>Hint 3</summary>

remove: swap the target with the array's last element (update its map entry), then pop the end.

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
    // Print each operation's result on its own line.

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
        // Print each operation's result on its own line.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Print each operation's result on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Print each operation's result on its own line.

```

## Sample test cases

**Test 1**

Input:

```
7
insert 1
remove 2
insert 2
getRandom
remove 1
insert 2
getRandom
```

Expected output:

```
true
false
true
1
true
false
2
```

