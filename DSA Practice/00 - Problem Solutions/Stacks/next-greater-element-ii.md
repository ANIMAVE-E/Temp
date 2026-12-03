# Next Greater Element II

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: a wrapped forward scan per position versus a monotonic stack processed twice conceptually to simulate circular wrap-around.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/next-greater-element-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/next-greater-element-ii

## 1. Problem Statement

Given a CIRCULAR integer array nums (the last element's next is the first element), return the next greater number for every element in nums. The next greater number of x is the first number GREATER than x when traversing the array circularly (wrapping around if necessary). If no such greater number exists anywhere in the circle, return -1 for that position.

![](../images/next-greater-element-ii/1785051487037-5156143.png)

*Conceptually walking the array twice (via i % n) simulates the circular wrap-around, letting the standard monotonic stack technique apply directly*

| Aspect | Detail |
|---|---|
| Input | A circular integer array nums |
| Output | An array where each entry is the next greater number, searching circularly, or -1 if none exists |
| Goal | Correctly handle the circular wrap-around while still resolving every position in O(n) |
| Constraints | 1 <= nums.length <= 10^4; -10^9 <= nums[i] <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Next greater element," but the array WRAPS AROUND (circular) | The standard monotonic decreasing stack technique, extended to handle wrap-around |
| A position near the END of the array might need to find its answer near the BEGINNING | Conceptually processing the array TWICE (using modular indexing) simulates wrapping around, without needing to physically duplicate the array |

---

## 3. Understand the Problem

This is exactly Next Greater Element I's core question, but applied to a SINGLE circular array: since the array wraps around, a position near the end might find its next greater value by continuing the search from the very beginning.

> **Analogy: Finding the Next Taller Person Around a Circular Table**
> 
> Imagine people seated around a circular table (not a straight line), and asking, for each person, who is the next taller person sitting somewhere further around the table (continuing past the last seat back to the first, if needed)? Walking around the table TWICE (conceptually) ensures that even someone seated near the "end" gets a fair chance to find a taller person sitting near the "beginning."

![](../images/next-greater-element-ii/1785051489716-16921870.png)

*Only pushing new stack entries during the FIRST pass avoids ever considering the same index as a candidate answer for itself during the second pass*

---

## 4. Understand with Examples

### Example: nums = [1,2,1]

| Index (value) | Next greater (circular) | Why |
|---|---|---|
| 0 (1) | 2 | The very next element, 2, qualifies |
| 1 (2) | -1 | Nothing anywhere in the circle (index 2's value 1, then wrapping to index 0's value 1) is greater than 2 |
| 2 (1, the last element) | 2 | Wrapping around circularly, index 0's value 2 is found and qualifies |

### Example: nums = [1,2,3,4,3]

| Index (value) | Next greater (circular) | Why |
|---|---|---|
| 3 (4) | -1 | 4 is the overall maximum; nothing anywhere (including wrapping around) is greater |
| 4 (3, the last element) | 4 | Wrapping around circularly past the end: index 0 (1) and index 1 (2) are too small, but index 3 (4) qualifies once the search continues past index 2 (3, not strictly greater) |

---

## 5. How Should We Think?

Recognizing this as Next Greater Element I applied to a SINGLE circular array, the key adaptation is simulating the wrap-around by conceptually processing the array TWICE, using modular indexing, while being careful not to push duplicate index entries during the second pass.

> 💡 **Building the Intuition**
> 
> Observation 1: This is structurally identical to the standard "next greater element" monotonic stack technique, just needing to also consider positions that come "after wrapping around" from the end back to the beginning.  
>   
> Observation 2: Conceptually iterating from 0 to 2n-1, but using idx = i % n to map back into the actual array indices, directly simulates walking the circular array twice, letting any position's search extend past the array's literal end.  
>   
> Observation 3: During the SECOND conceptual pass (i >= n), NEW indices should NOT be pushed onto the stack again, since that would duplicate work and could incorrectly resolve an index against ITSELF; the second pass exists only to let already-pushed (from the first pass) indices find matches that appear "after wrapping."  
>   
> Observation 4: Any indices STILL remaining on the stack after the full 2n iterations genuinely have no next greater element anywhere in the circle, correctly defaulting to -1.

This is the standard monotonic decreasing stack technique, extended by conceptually processing the array twice (via modular indexing) to correctly simulate circular wrap-around.

---

## 6. Brute Force Solution

For each position, search forward up to n-1 steps (wrapping around using modular arithmetic), returning the first value found strictly greater.

### Step by step algorithm

- For each index i, try up to n-1 steps forward, computing the wrapped index j = (i + step) % n at each step.
- The first j found with nums[j] > nums[i] gives the answer; if none is found within n-1 steps, the answer stays -1.

**python**

```python
def next_greater_elements(nums):
    n = len(nums)
    result = [-1] * n
    for i in range(n):
        for step in range(1, n):                                           # search up to n-1 steps forward, wrapping around circularly
            j = (i + step) % n
            if nums[j] > nums[i]:
                result[i] = nums[j]
                break
    return result


if __name__ == "__main__":
    print(next_greater_elements([1, 2, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] nextGreaterElements(int[] nums) {
        int n = nums.length;
        int[] result = new int[n];
        Arrays.fill(result, -1);
        for (int i = 0; i < n; i++) {
            for (int step = 1; step < n; step++) {                                    // search up to n-1 steps forward, wrapping around circularly
                int j = (i + step) % n;
                if (nums[j] > nums[i]) {
                    result[i] = nums[j];
                    break;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, 2, 1};
        System.out.println(Arrays.toString(solution.nextGreaterElements(nums)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> nextGreaterElements(vector<int>& nums) {
    int n = nums.size();
    vector<int> result(n, -1);
    for (int i = 0; i < n; i++) {
        for (int step = 1; step < n; step++) {                                       // search up to n-1 steps forward, wrapping around circularly
            int j = (i + step) % n;
            if (nums[j] > nums[i]) {
                result[i] = nums[j];
                break;
            }
        }
    }
    return result;
}

int main() {
    vector<int> nums = {1, 2, 1};
    vector<int> result = nextGreaterElements(nums);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Using modular arithmetic (i + step) % n directly simulates walking forward through the array while wrapping around at the end.
- Limiting the search to n-1 steps prevents ever revisiting the ORIGINAL starting index itself as a candidate answer.

---

## 7. Analyze the Brute Force

Correctly finds each position's circular next greater element, since the wrapped search directly matches the problem's definition.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case.  
> **Space:** O(1) extra (excluding the output).

**Limitation:** repeating a forward (wrapped) scan for every position is wasteful; a single monotonic stack pass, processed twice conceptually, resolves ALL positions' answers simultaneously.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans (with wrap-around) for every position independently. Instead, conceptually iterate from 0 to 2n-1, mapping each i to idx = i % n. Apply the standard monotonic decreasing stack technique throughout, but only PUSH new indices during the first pass (i < n); the second pass exists purely to let already-pushed indices find matches that appear after conceptually wrapping around.

Initialize a result array of -1s and an empty stack. For i from 0 to 2n-1: let idx = i % n; while the stack is non-empty and nums[stack top] < nums[idx], pop that index and set its result to nums[idx]; if i < n, push idx. Indices left on the stack after the full 2n iterations keep their default -1.

---

## 9. Optimized Solution

Process the array conceptually twice using modular indexing, applying the standard monotonic decreasing stack technique, but pushing new indices only during the first pass.

### Dry run for nums = [1,2,1] (n=3, so i ranges 0 to 5)

| i | idx (i%3) | Action | Stack after |
|---|---|---|---|
| 0 | 0 (val 1) | Push (first pass) | [0] |
| 1 | 1 (val 2) | nums[0]=1 < 2: pop 0, result[0]=2. Push 1 (first pass) | [1] |
| 2 | 2 (val 1) | nums[1]=2 not < 1: push 2 (first pass) | [1,2] |
| 3 | 0 (val 1) | nums[2]=1 not =n, no push | [1,2] |
| 4 | 1 (val 2) | nums[2]=1 =n, no push | [1] |
| 5 | 2 (val 1) | nums[1]=2 not =n, no push | [1] |

> **Final answer**
> 
> result[0]=2, result[2]=2, and index 1 remains unresolved (stays -1), giving [2,-1,2], matching the expected output.

**python**

```python
def next_greater_elements(nums):
    n = len(nums)
    result = [-1] * n
    stack = []                                                              # a monotonic DECREASING stack of indices still awaiting their answer
    for i in range(2 * n):                                                  # conceptually walk the array TWICE, to simulate wrap-around
        idx = i % n
        while stack and nums[stack[-1]] < nums[idx]:                       # nums[idx] resolves everything smaller waiting on the stack
            result[stack.pop()] = nums[idx]
        if i < n:
            stack.append(idx)                                              # only PUSH new indices during the first pass (avoids duplicates)
    return result


if __name__ == "__main__":
    print(next_greater_elements([1, 2, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] nextGreaterElements(int[] nums) {
        int n = nums.length;
        int[] result = new int[n];
        Arrays.fill(result, -1);
        Deque<Integer> stack = new ArrayDeque<>();                                    // a monotonic DECREASING stack of indices still awaiting their answer
        for (int i = 0; i < 2 * n; i++) {                                              // conceptually walk the array TWICE, to simulate wrap-around
            int idx = i % n;
            while (!stack.isEmpty() && nums[stack.peek()] < nums[idx]) {                 // nums[idx] resolves everything smaller waiting on the stack
                result[stack.pop()] = nums[idx];
            }
            if (i < n) stack.push(idx);                                                    // only PUSH new indices during the first pass (avoids duplicates)
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, 2, 1};
        System.out.println(Arrays.toString(solution.nextGreaterElements(nums)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> nextGreaterElements(vector<int>& nums) {
    int n = nums.size();
    vector<int> result(n, -1);
    vector<int> stack;                                                                    // a monotonic DECREASING stack of indices still awaiting their answer
    for (int i = 0; i < 2 * n; i++) {                                                      // conceptually walk the array TWICE, to simulate wrap-around
        int idx = i % n;
        while (!stack.empty() && nums[stack.back()] < nums[idx]) {                            // nums[idx] resolves everything smaller waiting on the stack
            result[stack.back()] = nums[idx];
            stack.pop_back();
        }
        if (i < n) stack.push_back(idx);                                                       // only PUSH new indices during the first pass (avoids duplicates)
    }
    return result;
}

int main() {
    vector<int> nums = {1, 2, 1};
    vector<int> result = nextGreaterElements(nums);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n): the 2n conceptual iterations still bound each index to at most one push and one pop overall.  
> **Space:** O(n), for the stack and result array.

### Why This Works

The second conceptual pass (i from n to 2n-1) lets indices that are STILL on the stack after the first pass (meaning they had not yet found a bigger value anywhere from their position to the array's literal end) get a chance to find a match by "continuing" the search from the array's beginning, exactly simulating circular wrap-around. Not pushing NEW indices during the second pass prevents any index from ever being compared against a duplicate of itself, keeping the logic correct.

| Case | What happens |
|---|---|
| First pass (i < n) | Standard next-greater-element logic, plus pushing new indices as usual |
| Second pass (i >= n) | Continues resolving indices still on the stack (from wrap-around), but does NOT push any new indices |
| Indices remaining on the stack after both passes | Genuinely have no next greater element anywhere in the circle: stay -1 |

### Code walkthrough

- The modulo operation (i % n) is what maps the conceptual "2n" range back onto the actual array indices, without ever physically duplicating the array itself.
- The condition "if i < n: push" is the single key adaptation from the standard non-circular version, preventing incorrect duplicate pushes during the second conceptual pass.
- The result array's default of -1 directly and correctly represents "no next greater element found anywhere in the circle."

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (wrapped forward scan per position) | O(n^2) | O(1) extra | Repeats scanning work, with wrap-around, across every position |
| Optimized (monotonic stack, conceptual double pass) | O(n) | O(n) | Resolves every position's answer simultaneously, correctly handling wrap-around |

---

## 11. Key Takeaways

Circular array variants of monotonic stack problems can typically be handled by conceptually processing the array TWICE using modular indexing, being careful to only push NEW candidates during the first pass, letting the second pass purely resolve wrap-around matches for candidates already pending.

### Common mistakes

- Pushing new indices during the SECOND conceptual pass as well, which would incorrectly duplicate work and could cause an index to match against itself.
- Physically duplicating the array (nums + nums) instead of using modular indexing, which works but uses unnecessary extra memory.
- Forgetting the circular wrap-around entirely and applying the plain Next Greater Element I logic, which would miss valid matches that only appear after wrapping.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single-element array | The result is [-1], since an element cannot be its own next greater element even when wrapping around |
| All elements equal | No element is ever STRICTLY greater than another, so every result stays -1 |
| The array's maximum value appears exactly once | That position's result is always -1, since nothing anywhere (including after wrapping) can be greater than the overall maximum |

### Interview tips

- Explicitly stating "this is Next Greater Element I, but processed twice conceptually via modular indexing to simulate wrap-around" demonstrates the exact adaptation needed, building directly on already-known pattern knowledge.

> **If The Interviewer Says This, Think This**
> 
> "Next greater element, but the array is CIRCULAR" points toward the standard monotonic stack technique, adapted by conceptually processing the array twice via modular indexing.

### Interview Follow-up Questions

- Why is it safe (and correct) to only push during the FIRST pass? Because by the time the second pass begins, every index has already had its chance to be pushed; the second pass exists solely to let PENDING indices find a wrap-around match, not to introduce new candidates.
- How would you adapt this for a doubly circular structure needing BOTH forward and backward wrap-around answers simultaneously? Two separate passes (or two separate stacks) would be needed, one processing the array forward for "next" and one backward for "previous," each with its own conceptual doubling.
- What is the exact space savings of using modular indexing over physically duplicating the array? Avoids an extra O(n) array (nums + nums), though the stack and result array still require O(n) regardless.

### Pattern Connections

- A circular extension of the monotonic stack "next greater element" pattern from Next Greater Element I, using the "process twice via modular indexing" technique that generalizes to other circular-array monotonic stack problems.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(1) extra space.  
> Optimized (monotonic stack, conceptual double pass): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic decreasing stack, extended for circular arrays via conceptual double-pass processing
- **Core Idea:** Iterate from 0 to 2n-1 using idx = i % n to simulate wrap-around; only push new indices during the first pass, letting the second pass resolve pending wrap-around matches
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Pushing new indices ONLY during the first pass is what correctly prevents duplicate/self-matching work during the second, wrap-around pass
- **Interview Difficulty:** Medium
- **One-line memory trick:** Iterate i from 0 to 2n-1, idx=i%n, standard monotonic-stack logic, but only push when i < n

---

# Practice in the code editor

## Problem

Given a circular integer array nums (i.e., the next element of nums[nums.length - 1] is nums[0]), return the next greater number for every element in nums.

The next greater number of a number x is the first greater number to its traversing-order next in the array, which means you could search circularly to find its next greater number. If it doesn't exist, return -1 for this number.

For each index i, look at nums[i + 1], nums[i + 2], and so on, wrapping around to nums[0] after the last element, and stop after checking every other element once. The answer for index i is the first value found that is strictly greater than nums[i]. The array may contain duplicates; an equal value is not greater. Every copy of the maximum value gets -1.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print n integers, the next greater number of each element in order, space-separated on a single line.

## Examples

**Example 1**

```
Input:  nums = [1,2,1]
Output: [2,-1,2]
```

The first 1's next greater number is 2. The number 2 can't find a next greater number. The second 1's next greater number needs to search circularly, which is also 2.
**Example 2**

```
Input:  nums = [1,2,3,4,3]
Output: [2,3,4,-1,4]
```

1 -> 2, 2 -> 3 and 3 -> 4 are found directly to the right. 4 is the maximum, so it gets -1. The last 3 wraps around and scans 1, 2, 3, 4, finding 4.

## Constraints

- `1 <= nums.length <= 10^4`
- `-10^9 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

This is Next Greater Element I, adapted for a circular array.

</details>

<details><summary>Hint 2</summary>

Conceptually iterate from 0 to 2n-1, using idx = i % n to simulate wrap-around, with a monotonic decreasing stack.

</details>

<details><summary>Hint 3</summary>

Only push new indices during the first pass (i < n); the second pass lets pending indices find a wrap-around match.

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
    // nums is CIRCULAR. For each element, find the next strictly
    // greater element, searching circularly (wrapping past the end if
    // needed), or -1 if none exists anywhere in the circle. Conceptually
    // process the array twice (index i % n) with a monotonic decreasing
    // stack, only pushing new indices during the first pass. Print the
    // results space-separated.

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
        // nums is CIRCULAR. For each element, find the next strictly
        // greater element, searching circularly (wrapping past the end if
        // needed), or -1 if none exists anywhere in the circle. Conceptually
        // process the array twice (index i % n) with a monotonic decreasing
        // stack, only pushing new indices during the first pass. Print the
        // results space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # nums is CIRCULAR. For each element, find the next strictly
    # greater element, searching circularly (wrapping past the end if
    # needed), or -1 if none exists anywhere in the circle. Conceptually
    # process the array twice (index i % n) with a monotonic decreasing
    # stack, only pushing new indices during the first pass. Print the
    # results space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// nums is CIRCULAR. For each element, find the next strictly
// greater element, searching circularly (wrapping past the end if
// needed), or -1 if none exists anywhere in the circle. Conceptually
// process the array twice (index i % n) with a monotonic decreasing
// stack, only pushing new indices during the first pass. Print the
// results space-separated.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 1
```

Expected output:

```
2 -1 2
```
**Test 2**

Input:

```
5
1 2 3 4 3
```

Expected output:

```
2 3 4 -1 4
```

