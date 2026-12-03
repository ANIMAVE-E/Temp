# Peeking Iterator

Difficulty: **Beginner** · Level 4 · 9 min read · Tags: design, iterator, array · Category: Data Structure Design

> Brute force to optimized: draining the entire sequence upfront versus a single one-slot lookahead cache added on top of a forward-only iterator.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/peeking-iterator  
Code editor: https://algorithmxlr8.io/solve-dsa/peeking-iterator

## 1. Problem Statement

**Problem Summary:** Design an iterator that supports the peek() operation on an existing iterator, in addition to the standard hasNext() and next() operations. peek() returns the next element WITHOUT advancing the iterator, so a subsequent next() call still returns that same element.

![](../images/peeking-iterator/1785417827581-937749389.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | An existing Iterator interface (with next() and hasNext()), wrapped by PeekingIterator |
| Output | peek() returns the next value without consuming it; next() and hasNext() behave as usual |
| Goal | Add peek() functionality using only ONE extra cached slot, without extra passes over the data |
| Constraints | At most 1000 calls to next, hasNext, and peek combined |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "View the next item without consuming it" | A one-slot cache: pull one item ahead of time and hold onto it until next() is actually called |
| Wrapping an existing iterator interface with new functionality | The decorator pattern: wrap the existing interface, only adding the new capability on top |

---

## 3. Understand the Problem

The underlying iterator only supports consuming values one at a time via next(), with no way to "look ahead" without consuming. Since there is no way to push a value back into the underlying iterator once retrieved, the PeekingIterator must retrieve and cache that value itself, only handing it off ("consuming" it) on the next actual next() call.

> **Analogy: Peeking at the Next Card in a Deck Before Drawing It**
> 
> Picture wanting to look at the next card in a deck of cards without actually taking it out. Since the deck itself does not support "just looking," you would need to physically pull the next card, look at it, and hold onto it yourself, only handing it over as the "next draw" when actually asked.

![](../images/peeking-iterator/1785417829674-92358180.png)

*peek() caches the underlying next() call; next() drains the cache first if present*

---

## 4. Understand with Examples

### Example: arr = [1, 2, 3], calls = [next, peek, next, next, hasNext]

| Call | Result | Explanation |
|---|---|---|
| next() | 1 | Returns 1, advances past it |
| peek() | 2 | Shows 2 without consuming it |
| next() | 2 | Returns the SAME 2 that was peeked |
| next() | 3 | Returns 3, the next fresh value |
| hasNext() | false | No more elements remain |

---

## 5. How Should We Think?

Before trying to "look ahead" directly on the underlying iterator (which it does not support), notice that a single cached value plus a flag tracking whether that cache is currently filled is enough to implement peek() correctly on top of any next()/hasNext()-only iterator.

> 💡 **Building the Intuition**
> 
> Observation 1: The underlying iterator can only be advanced forward via next(); there is no way to "undo" a next() call once made.  
>   
> Observation 2: To implement peek() without consuming a value from the caller's perspective, the PeekingIterator must call the underlying next() ITSELF, and hold onto that retrieved value internally rather than handing it back to the underlying iterator.  
>   
> Observation 3: A single cached slot and a boolean flag ("is there currently a peeked-but-not-yet-returned-via-next value cached?") is sufficient state to track this correctly.  
>   
> Observation 4: next() must check this cache FIRST: if something is cached, return and clear it (marking it as consumed); otherwise, fall through to calling the underlying next() directly. Similarly, hasNext() should report true if either the cache holds a value OR the underlying iterator still has more.

This leads to maintaining one cached value and a flag: peek() fills the cache (calling the underlying next() if not already cached) and returns it; next() drains the cache if present, otherwise calls the underlying next() directly; hasNext() checks both the cache and the underlying iterator.

---

## 6. Brute Force Solution

A common (but flawed) instinct is to try to make peek() and next() both call the underlying next() independently, hoping to somehow "rewind." Since the underlying iterator provides no rewind capability, a more literal "brute" approach is to eagerly materialize the ENTIRE sequence into an array upfront (using next() and hasNext() until exhausted), then implement peek/next/hasNext as simple index-based array operations.

### Step by step algorithm

- Immediately drain the underlying iterator entirely into an array, calling next() until hasNext() is false.
- Maintain a simple index into this array.
- peek() returns the element at the current index without advancing it; next() returns it and advances; hasNext() checks if the index is still within bounds.

**python**

```python
class PeekingIteratorBrute:
    def __init__(self, iterator):
        self.data = []
        while iterator.has_next():                 # drain the ENTIRE iterator upfront
            self.data.append(iterator.next())
        self.idx = 0

    def peek(self):
        return self.data[self.idx]

    def next(self):
        val = self.data[self.idx]
        self.idx += 1
        return val

    def has_next(self):
        return self.idx < len(self.data)
```

**java**

```java
import java.util.*;

class PeekingIteratorBrute {
    List<Integer> data = new ArrayList<>();
    int idx = 0;

    PeekingIteratorBrute(Iterator<Integer> iterator) {
        while (iterator.hasNext()) data.add(iterator.next());   // drain the ENTIRE iterator upfront
    }

    Integer peek() { return data.get(idx); }
    Integer next() { return data.get(idx++); }
    boolean hasNext() { return idx < data.size(); }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class PeekingIteratorBrute {
public:
    vector<int> data;
    int idx = 0;

    PeekingIteratorBrute(Iterator& iterator) {
        while (iterator.hasNext()) data.push_back(iterator.next());  // drain the ENTIRE iterator upfront
    }

    int peek() { return data[idx]; }
    int next() { return data[idx++]; }
    bool hasNext() { return idx < (int)data.size(); }
};
```

### Why the code is written this way

- Materializing the whole sequence upfront sidesteps the "no rewind" limitation entirely, since everything becomes simple array indexing.
- This works, but pays an unnecessary O(n) upfront cost and O(n) space, even if only a few elements are ever actually consumed.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) upfront to drain the iterator, O(1) per subsequent operation.  
> **Space:** O(n), storing the entire sequence regardless of how much is actually used.

**Limitation:** materializing everything upfront defeats part of the purpose of an iterator (lazy, on-demand access); a single cached slot achieves the same peek() capability without ever needing more than O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why draining everything upfront is unnecessary: peek() only ever needs to look ONE element ahead, not the entire remaining sequence.  
>   
> The single-slot caching trick: when peek() is called and nothing is currently cached, call the underlying next() once, store the result in a cache slot, and mark the cache as filled; return that cached value.  
>   
> How next() interacts with the cache: if the cache is filled (a peek() happened since the last next()), return and clear the cached value instead of calling the underlying next() again; otherwise, call the underlying next() directly.  
>   
> The core idea: exactly one item of "lookahead" state, filled lazily only when peek() is actually called, is all that is needed, preserving the lazy, on-demand nature of iteration.

Maintain a single cached value and a boolean flag. peek() fills the cache via the underlying next() if not already filled, and returns it. next() returns and clears the cache if filled, otherwise calls the underlying next() directly. hasNext() is true if the cache is filled or the underlying iterator still has elements.

---

## 9. Optimized Solution

### Dry run for arr = [1, 2, 3]

| Call | Cache before | Action | Cache after | Returned |
|---|---|---|---|---|
| next() | empty | no cache, call underlying next() | empty | 1 |
| peek() | empty | call underlying next(), cache it | filled (2) | 2 |
| next() | filled (2) | drain the cache | empty | 2 |
| next() | empty | no cache, call underlying next() | empty | 3 |

![](../images/peeking-iterator/1785417832911-541458326.png)

*A single cached value and flag give peek() capability with O(1) extra space*

**python**

```python
class PeekingIterator:
    def __init__(self, iterator):
        self.iterator = iterator
        self.cached = None
        self.has_cached = False

    def peek(self):
        if not self.has_cached:
            self.cached = self.iterator.next()          # pull one ahead, cache it
            self.has_cached = True
        return self.cached

    def next(self):
        if self.has_cached:
            self.has_cached = False                        # drain the cache
            return self.cached
        return self.iterator.next()

    def has_next(self):
        return self.has_cached or self.iterator.has_next()
```

**java**

```java
import java.util.*;

class PeekingIterator implements Iterator<Integer> {
    Iterator<Integer> iterator;
    Integer cached = null;
    boolean hasCached = false;

    PeekingIterator(Iterator<Integer> iterator) {
        this.iterator = iterator;
    }

    public Integer peek() {
        if (!hasCached) {
            cached = iterator.next();                        // pull one ahead, cache it
            hasCached = true;
        }
        return cached;
    }

    public Integer next() {
        if (hasCached) {
            hasCached = false;                                 // drain the cache
            return cached;
        }
        return iterator.next();
    }

    public boolean hasNext() {
        return hasCached || iterator.hasNext();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class PeekingIterator {
public:
    Iterator iterator;
    int cached = 0;
    bool hasCached = false;

    PeekingIterator(const Iterator& iter) : iterator(iter) {}

    int peek() {
        if (!hasCached) {
            cached = iterator.next();                          // pull one ahead, cache it
            hasCached = true;
        }
        return cached;
    }

    int next() {
        if (hasCached) {
            hasCached = false;                                   // drain the cache
            return cached;
        }
        return iterator.next();
    }

    bool hasNext() const {
        return hasCached || iterator.hasNext();
    }
};
```

### Why This Works

Since the underlying iterator can only move forward, the PeekingIterator itself becomes the ONLY place that "remembers" a value has already been pulled but not yet officially returned via next(). The single cached slot plus flag exactly captures this state: peek() ensures something is cached (pulling ahead exactly once if needed) and returns it; next() checks the cache first (draining it if present) before ever calling the underlying next() again, guaranteeing no value is ever skipped or duplicated.

> **Time and Space Complexity**
> 
> **Time:** O(1) for peek, next, and hasNext.  
> **Space:** O(1) extra, just the cached slot and flag.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Drain the entire iterator upfront | O(n) upfront, O(1) per call after | O(n) | Works, but defeats the lazy nature of iteration and wastes memory. |
| Single cached slot, filled lazily | O(1) per call | O(1) | The expected, minimal, and idiomatic solution. |

---

## 11. Key Takeaways

Peeking Iterator is the canonical example of the "one-slot lookahead cache" technique for adding peek() capability to any forward-only iterator, without needing to draw more than one extra element ahead at any time.

### Common Mistakes

- Calling the underlying next() again inside next() even when a value is already cached, silently skipping an element.
- Forgetting to account for the cache in hasNext(), incorrectly reporting no more elements when a peeked value is still pending.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| peek() called multiple times in a row without an intervening next() | Returns the SAME cached value every time, never advancing further. |
| peek() called as the very last operation with no next() afterward | The cached value is simply never consumed, which is fine. |

### Interview Tips

Explicitly stating "since the underlying iterator cannot rewind, the wrapper itself must hold the one-item lookahead" clarifies the core design constraint driving the whole solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"add a look-ahead capability to a forward-only iterator"**, think: cache exactly one pulled-ahead value, drain it on the next real next() call.

### Interview Follow-up Questions

- How would you extend this to peek() k elements ahead instead of just 1?
- How would you implement this as a generic wrapper usable with any iterator type, not just integers?

### Pattern Connections

- Flatten Nested List Iterator and Zigzag Iterator, other "wrap an iterator with extra behavior" design problems.
- The decorator design pattern generally, wrapping an existing interface with additional capability.

> **Complexity Summary**
> 
> The upfront-drain approach costs O(n) time and space initially; the single-cache approach costs O(1) time and space per operation, the standard idiomatic solution.

---

## 12. Final Summary

- **Pattern:** a one-slot lookahead cache, wrapping a forward-only iterator to add peek() capability.
- **Core Idea:** peek() pulls one value ahead via the underlying next() (if not already cached) and returns it; next() drains the cache first if present.
- **Time:** O(n) upfront for the drain-everything approach, O(1) per call for the cached-slot approach.
- **Space:** O(n) versus O(1).
- **Most Important Observation:** since the underlying iterator cannot rewind, the wrapper itself must remember any value pulled ahead of time.
- **Interview Difficulty:** a classic, accessible design problem testing careful state management around a simple cache.
- **One line memory trick:** cache one pulled-ahead value; next() drains it first, peek() fills it if empty.

---

# Practice in the code editor

## Problem

Design an iterator that supports the peek operation on an existing iterator in addition to the hasNext and the next operations.

Implement the PeekingIterator class:
- PeekingIterator(Iterator nums) Initializes the object with the given integer iterator iterator.
- int next() Returns the next element in the array and moves the pointer to the next element.
- boolean hasNext() Returns true if there are still elements in the array.
- int peek() Returns the next element in the array without moving the pointer.

Note: Each language may have a different implementation of the constructor and Iterator, but they all support the int next() and boolean hasNext() functions. Here the underlying iterator walks over the given array from left to right. Calling peek any number of times does not change what the next call to next returns.

Input format: The first line contains an integer n, the length of the array. The second line contains n space-separated integers, the elements in iteration order. The third line contains an integer q, the number of operations. Each of the next q lines contains one operation: next, peek or hasNext.

Output format: Print q lines, one per operation in order. For next and peek print the returned integer; for hasNext print true or false.

## Examples

**Example 1**

```
Input:  nums = [1,2,3], operations = [next, peek, next, next, hasNext]
Output: [1,2,2,3,false]
```

next() returns 1 and the pointer moves to 2. peek() returns 2 without moving the pointer. next() returns 2 and the pointer moves to 3. next() returns 3 and the pointer moves past the end. hasNext() returns false.

## Constraints

- `1 <= nums.length <= 1000`
- `1 <= nums[i] <= 1000`
- `All the calls to next and peek are valid`
- `At most 1000 calls will be made to next, hasNext, and peek`

## Hints

<details><summary>Hint 1</summary>

Maintain one cached value and a flag for whether it is currently filled.

</details>

<details><summary>Hint 2</summary>

peek() fills the cache (via the underlying next()) if empty, and returns it.

</details>

<details><summary>Hint 3</summary>

next() drains the cache first if filled, otherwise calls the underlying next() directly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];
    int q;
    cin >> q;
    cin.ignore();

    // Write your solution here.
    // For each operation, print the result on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();
        int q = sc.nextInt();

        // Write your solution here.
        // For each operation, print the result on its own line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split())) if n > 0 else []
    q = int(input())

    # Write your solution here.
    # For each operation, print the result on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let ptr = 0;
const n = parseInt(data[ptr++]);
const arr = n > 0 ? data[ptr++].split(/\s+/).map(Number) : [];
const q = parseInt(data[ptr++]);

// Write your solution here.
// For each operation, print the result on its own line.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 3
5
next
peek
next
next
hasNext
```

Expected output:

```
1
2
2
3
false
```

