# Find the Duplicate Number

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: a hash map count versus Floyd's cycle detection applied to the array reframed as an implicit linked structure.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-the-duplicate-number  
Code editor: https://algorithmxlr8.io/solve-dsa/find-the-duplicate-number

## 1. Problem Statement

Given an array of integers nums containing n + 1 integers, where each integer is in the range [1, n] inclusive, there is exactly one repeated number in nums (though it may appear more than twice). Find and return this repeated number, WITHOUT modifying the array, and using only O(1) extra space.

![](../images/find-the-duplicate-number/1785021382683-745506922.png)

*Treating each index as a node and nums[index] as its "next pointer" turns this array problem into a linked-list cycle detection problem*

| Aspect | Detail |
|---|---|
| Input | An array nums of n + 1 integers, each in the range [1, n] |
| Output | The single repeated value |
| Goal | Find the duplicate WITHOUT modifying the array and using O(1) extra space |
| Constraints | 1 <= n <= 10^5; nums.length == n + 1; 1 <= nums[i] <= n; exactly one integer appears more than once |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| n+1 values, each strictly in range [1, n], guarantees at least one repeat (pigeonhole principle) | Values can be treated as "pointers" into the array itself (since every value is a valid index), turning the array into an implicit linked structure |
| O(1) space AND no modifying the array explicitly required | Floyd's cycle detection (the exact same technique as Linked List Cycle II), applied to this implicit "linked list" |

---

## 3. Understand the Problem

Since every value in the array is itself a valid index (1 to n), the array can be reinterpreted as a linked structure: starting at index 0, "follow" to index nums[0], then to index nums[nums[0]], and so on. Because the duplicate value causes TWO different indices to both point to the SAME next index, this implicit structure is guaranteed to contain a cycle, and the duplicate value is exactly the cycle's entry point.

> **Analogy: A Game of "Follow the Number" That Must Loop**
> 
> Imagine standing at position 0, and the rule is "look at the number written there, then walk to THAT position number." Since there are only n possible positions to walk to but n+1 numbers guaranteeing a repeat, this walk is mathematically guaranteed to eventually revisit some position it has already been to, forming a loop. The single repeated NUMBER in the array is exactly the position where two different paths converge into that loop, which is precisely the loop's entrance.

![](../images/find-the-duplicate-number/1785021384720-162819538.png)

*The duplicate value is the ONLY value referenced by more than one index, so it must be exactly where the implicit "list" cycles back on itself*

---

## 4. Understand with Examples

### Example: nums = [1,3,4,2,2]

| Step | Result | Why |
|---|---|---|
| Follow the implicit chain from index 0: 0 -> nums[0]=1 -> nums[1]=3 -> nums[3]=2 -> nums[2]=4 -> nums[4]=2 -> ... (2 repeats) | A cycle is detected entering at value 2 | Value 2 is referenced by BOTH index 3 and index 4 (nums[3]=2 and nums[4]=2), making it the cycle's entrance |
| Answer | 2 | The single repeated value |

### Example: nums = [3,1,3,4,2]

| Step | Result | Why |
|---|---|---|
| Follow the implicit chain: 0 -> nums[0]=3 -> nums[3]=4 -> nums[4]=2 -> nums[2]=3 -> ... (3 repeats) | A cycle is detected entering at value 3 | Value 3 is referenced by BOTH index 0 and index 2, making it the cycle's entrance |
| Answer | 3 | The single repeated value |

---

## 5. How Should We Think?

Before reaching for a hash set or frequency map (which would use O(n) extra space, violating the constraint), notice that treating array VALUES as INDICES turns this into a disguised linked-list cycle detection problem, exactly like Linked List Cycle II.

> 💡 **Building the Intuition**
> 
> Observation 1: Since every value is a valid index (1 to n) and there are n+1 values, by the pigeonhole principle, at least one value MUST repeat.  
>   
> Observation 2: Defining "next(i) = nums[i]" turns the array into an implicit functional graph (each index points to exactly one other index), and the guaranteed repeat means this graph MUST contain a cycle.  
>   
> Observation 3: The duplicate value is special: it is the ONLY value pointed to by two DIFFERENT indices (since it appears more than once in the array), which is EXACTLY the defining property of a cycle's entrance node.  
>   
> Observation 4: This means Floyd's cycle detection (slow/fast pointers, then the two-phase find-the-entrance technique), the exact same algorithm as Linked List Cycle II, can be applied directly, using array indexing as the "next" operation instead of following actual pointers.  
>   
> Recognizing this problem as "Linked List Cycle II in disguise" is the single biggest insight required here.

This is Floyd's cycle detection (identical in structure to Linked List Cycle II), applied to the implicit linked structure formed by treating array values as indices.

---

## 6. Brute Force Solution

Use a hash map to count occurrences of every value; the very first value whose count exceeds 1 is the duplicate.

### Step by step algorithm

- Walk through the array, incrementing a count for each value in a hash map.
- The moment any value's count exceeds 1, that value is confirmed as the duplicate and can be returned immediately.

**python**

```python
def find_duplicate(nums):
    counts = {}
    for v in nums:
        counts[v] = counts.get(v, 0) + 1                                   # count how many times each value appears
        if counts[v] > 1:                                                  # the moment a value repeats, it must be THE duplicate
            return v
    return -1


if __name__ == "__main__":
    print(find_duplicate([1, 3, 4, 2, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int findDuplicate(int[] nums) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int v : nums) {
            counts.merge(v, 1, Integer::sum);                                       // count how many times each value appears
            if (counts.get(v) > 1) return v;                                           // the moment a value repeats, it must be THE duplicate
        }
        return -1;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, 3, 4, 2, 2};
        System.out.println(solution.findDuplicate(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findDuplicate(vector<int>& nums) {
    unordered_map<int, int> counts;
    for (int v : nums) {
        counts[v]++;                                                                  // count how many times each value appears
        if (counts[v] > 1) return v;                                                     // the moment a value repeats, it must be THE duplicate
    }
    return -1;
}

int main() {
    vector<int> nums = {1, 3, 4, 2, 2};
    cout << findDuplicate(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- A hash map directly counts occurrences regardless of the array's specific value range, generalizing beyond this problem's specific [1, n] constraint.
- Returning immediately upon detecting a count exceeding 1 avoids unnecessary further scanning once the answer is already known.

---

## 7. Analyze the Brute Force

Correctly identifies the duplicate value, since a hash map directly and reliably tracks occurrence counts.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass.  
> **Space:** O(n), for the hash map.

**Limitation:** the O(n) extra space directly violates this problem's O(1) space requirement; Floyd's cycle detection achieves the same result using only a few integer variables.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force needs O(n) space for a hash map. Instead, recognize that treating "nums[i]" as "the next index to visit" turns the array into an implicit linked structure guaranteed to contain a cycle (by the pigeonhole principle), with the duplicate value as exactly its entrance. Apply Floyd's two-phase cycle detection (identical to Linked List Cycle II) directly on this implicit structure.

Phase 1: initialize slow = nums[0], fast = nums[nums[0]]; advance slow by nums[slow] and fast by nums[nums[fast]] until they meet (confirming a cycle). Phase 2: reset one pointer to index 0 (representing the true starting point); advance both remaining pointers by nums[pointer] (same speed) until they meet again; that meeting point is the duplicate value.

---

## 9. Optimized Solution

Apply Floyd's two-phase cycle detection directly on the array, treating nums[i] as the "next" index/value.

### Dry run for nums = [1,3,4,2,2]

| Phase | Step | slow | fast |
|---|---|---|---|
| 1 (detect) | Start | 1 (nums[0]) | 3 (nums[nums[0]]=nums[1]) |
| 1 (detect) | Step 1 | 3 (nums[1]) | 4 (nums[nums[3]]=nums[2]) |
| 1 (detect) | Step 2 | 2 (nums[3]) | 2 (nums[nums[4]]=nums[2]) (met!) |
| 2 (locate) | ptr1=0, ptr2=2 (slow) | - | - |
| 2 (locate) | Step 1: ptr1=nums[0]=1, ptr2=nums[2]=4 | - | - |
| 2 (locate) | Step 2: ptr1=nums[1]=3, ptr2=nums[4]=2 | - | - |
| 2 (locate) | Step 3: ptr1=nums[3]=2, ptr2=nums[2]=4... | continues until they match at value 2 | - |

> **Final answer**
> 
> Both pointers converge at value 2, the correct duplicate, matching the expected result.

**python**

```python
def find_duplicate(nums):
    slow = nums[0]                                                          # phase 1: detect the cycle (treating index -> nums[index] as "next")
    fast = nums[nums[0]]
    while slow != fast:
        slow = nums[slow]
        fast = nums[nums[fast]]

    ptr1 = 0                                                                 # phase 2: locate the cycle's entrance (same trick as Linked List Cycle II)
    ptr2 = slow
    while ptr1 != ptr2:
        ptr1 = nums[ptr1]
        ptr2 = nums[ptr2]
    return ptr1


if __name__ == "__main__":
    print(find_duplicate([1, 3, 4, 2, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int findDuplicate(int[] nums) {
        int slow = nums[0];                                                          // phase 1: detect the cycle (treating index -> nums[index] as "next")
        int fast = nums[nums[0]];
        while (slow != fast) {
            slow = nums[slow];
            fast = nums[nums[fast]];
        }

        int ptr1 = 0;                                                                   // phase 2: locate the cycle's entrance (same trick as Linked List Cycle II)
        int ptr2 = slow;
        while (ptr1 != ptr2) {
            ptr1 = nums[ptr1];
            ptr2 = nums[ptr2];
        }
        return ptr1;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, 3, 4, 2, 2};
        System.out.println(solution.findDuplicate(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findDuplicate(vector<int>& nums) {
    int slow = nums[0];                                                              // phase 1: detect the cycle (treating index -> nums[index] as "next")
    int fast = nums[nums[0]];
    while (slow != fast) {
        slow = nums[slow];
        fast = nums[nums[fast]];
    }

    int ptr1 = 0;                                                                       // phase 2: locate the cycle's entrance (same trick as Linked List Cycle II)
    int ptr2 = slow;
    while (ptr1 != ptr2) {
        ptr1 = nums[ptr1];
        ptr2 = nums[ptr2];
    }
    return ptr1;
}

int main() {
    vector<int> nums = {1, 3, 4, 2, 2};
    cout << findDuplicate(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), both phases together still take a bounded number of linear steps.  
> **Space:** O(1) extra, only a few integer variables are used.

### Why This Works

The exact same mathematical proof from Linked List Cycle II applies here: after slow and fast meet, resetting one pointer to the TRUE start (index 0 in this array version) and advancing both remaining pointers at equal speed guarantees they meet again exactly at the cycle's entrance, which corresponds precisely to the duplicate value in this array framing.

| Case | What happens |
|---|---|
| Phase 1: slow and fast meet | Confirms a cycle exists (guaranteed by the pigeonhole principle here) |
| Phase 2: ptr1 (from index 0) and ptr2 (from the meeting point) meet | This meeting point is exactly the duplicate value |
| The array is never modified | Only index-following (nums[i]) is used, no swaps or in-place marking |

### Code walkthrough

- slow and fast are initialized one step ahead (using nums[0] and nums[nums[0]]) rather than both starting exactly at index 0, purely to allow a clean while-loop condition instead of a do-while.
- Phase 2 resets one pointer to TRUE index 0 (not a node value), representing the conceptual starting point of the "walk," exactly mirroring Linked List Cycle II's dummy-head reset.
- No node objects are created at all; every step is just an array index lookup, making this a very lightweight application of the technique.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (hash map counting) | O(n) | O(n) | Simple and general, but violates the O(1) space requirement |
| Optimized (Floyd's cycle detection on the implicit structure) | O(n) | O(1) extra | Treats array values as indices, reusing the exact Linked List Cycle II technique |

---

## 11. Key Takeaways

When an array's values are themselves valid indices into that same array, it can often be reframed as an implicit linked structure; if a repeat is guaranteed (pigeonhole principle), Floyd's cycle detection technique applies directly, achieving O(1) space where a hash-based approach would need O(n).

### Common mistakes

- Attempting to sort the array or use binary search on the VALUE range without first recognizing the more elegant cycle-detection reframing (a valid alternative, but more complex to reason about correctly).
- Forgetting that phase 2 must reset to TRUE index 0, not to nums[0] or some other value, when locating the cycle's entrance.
- Modifying the array in place (for example, via negation-marking) when the problem explicitly disallows it.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The duplicate value appears more than twice | Still correctly detected, since it remains the only value referenced by multiple indices |
| n = 1 (array has exactly 2 elements, both must be 1) | The cycle is trivially the shortest possible; the technique still correctly identifies 1 as the duplicate |
| The duplicate is the very first value encountered | Handled correctly, since the initial slow/fast setup already accounts for this |

### Interview tips

- Explicitly stating the connection to Linked List Cycle II ("this is the same cycle-detection technique, just on an implicit array-based structure") demonstrates strong pattern transfer across data structures.

> **If The Interviewer Says This, Think This**
> 
> "Array values are all valid INDICES into the same array, with a guaranteed duplicate, and O(1) space is required" points toward reframing the array as an implicit linked list and applying Floyd's cycle detection.

### Interview Follow-up Questions

- Why is a cycle GUARANTEED to exist here? By the pigeonhole principle: n+1 values, each restricted to [1, n], forces at least one repeat, which creates a node with two incoming "pointers," the hallmark of a cycle.
- Could binary search on the value range also solve this? Yes: count how many values are <= mid for each candidate mid, and binary search using that count to narrow down the duplicate, achieving O(n log n) time but WITHOUT modifying the array or needing extra space beyond O(1), as an alternative approach.
- How does this problem's technique relate to Linked List Cycle II? It is the mathematically identical algorithm, applied to an implicit "next" relationship (array indexing) instead of literal linked-list pointers.

### Pattern Connections

- A direct reapplication of Linked List Cycle II's two-phase Floyd's algorithm, reframed onto an array via the "value as index" trick, demonstrating that this technique generalizes beyond literal linked structures.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (Floyd's cycle detection on the implicit structure): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Floyd's cycle detection on an implicit linked structure (array values as indices)
- **Core Idea:** Treating nums[i] as "the next index" turns the guaranteed duplicate into a cycle's entrance; the exact same two-phase technique as Linked List Cycle II locates it
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** The pigeonhole principle guarantees a cycle exists, and the duplicate value is precisely the node referenced by two different indices, the cycle's entrance
- **Interview Difficulty:** Hard
- **One-line memory trick:** This is Linked List Cycle II, disguised: nums[i] IS the next pointer

---

# Practice in the code editor

## Problem

Given an array of integers nums containing n + 1 integers where each integer is in the range [1, n] inclusive.

There is only one repeated number in nums, return this repeated number.

The repeated number may appear two or more times, while every other value appears at most once. Because n + 1 values are taken from only n possible values, a repeated value always exists.

You must solve the problem without modifying the array nums and using only constant extra space.

Follow up: can you solve the problem in linear runtime complexity? Floyd's cycle detection on the mapping i -> nums[i], or a binary search over the value range that counts how many elements are <= mid, both meet the space limit.

Input format: the first line contains the length of the array, which is n + 1. The second line contains the n + 1 elements of nums separated by spaces.

Output format: print a single integer, the repeated number.

## Examples

**Example 1**

```
Input:  nums = [1,3,4,2,2]
Output: 2
```

The array has length 5, so n = 4 and every value lies in [1,4]. The value 2 appears twice (at indices 3 and 4), while 1, 3 and 4 appear once each.
**Example 2**

```
Input:  nums = [3,1,3,4,2]
Output: 3
```

The value 3 appears at indices 0 and 2. Every other value appears exactly once.

## Constraints

- `1 <= n <= 10^5`
- `nums.length == n + 1`
- `1 <= nums[i] <= n`
- `All the integers in nums appear only once except for precisely one integer which appears two or more times`

## Hints

<details><summary>Hint 1</summary>

Since every value is a valid index, treat nums[i] as 'the next index to visit,' turning the array into an implicit linked structure.

</details>

<details><summary>Hint 2</summary>

The guaranteed duplicate creates a cycle in this implicit structure (Floyd's cycle detection, slow/fast pointers, applies directly).

</details>

<details><summary>Hint 3</summary>

After slow and fast meet, reset one pointer to true index 0; advancing both at equal speed meets again exactly at the duplicate value.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // nums has n integers, each in the range [1, n-1], with exactly one
    // repeated value. Find and print the repeated value, without
    // modifying nums, using O(1) extra space (Floyd's cycle detection,
    // treating nums[i] as the "next" index, works well here).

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // nums has n integers, each in the range [1, n-1], with exactly one
        // repeated value. Find and print the repeated value, without
        // modifying nums, using O(1) extra space (Floyd's cycle detection,
        // treating nums[i] as the "next" index, works well here).
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # nums has n integers, each in the range [1, n-1], with exactly one
    # repeated value. Find and print the repeated value, without
    # modifying nums, using O(1) extra space (Floyd's cycle detection,
    # treating nums[i] as the "next" index, works well here).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// nums has n integers, each in the range [1, n-1], with exactly one
// repeated value. Find and print the repeated value, without
// modifying nums, using O(1) extra space (Floyd's cycle detection,
// treating nums[i] as the "next" index, works well here).

```

## Sample test cases

**Test 1**

Input:

```
5
1 3 4 2 2
```

Expected output:

```
2
```
**Test 2**

Input:

```
5
3 1 3 4 2
```

Expected output:

```
3
```

