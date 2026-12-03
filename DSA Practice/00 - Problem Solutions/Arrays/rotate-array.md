# Rotate Array

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: arrays · Category: Arrays

> Brute force to optimized: one step at a time versus direct placement versus the in place three reversal trick.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/rotate-array  
Code editor: https://algorithmxlr8.io/solve-dsa/rotate-array

## 1. Problem Statement

**Problem Summary:** Given an array nums and an integer k, rotate the array to the right by k steps, in place, so the last k elements wrap around to the front while everything else shifts right.

![](../images/rotate-array/1784798069252-134399340.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Rotate nums to the right by k steps, in place, wrapping the last k elements around to the front. |
| Input | nums, an array of integers of size n, and k, a non negative integer. |
| Output | The same array, modified in place, no return value needed. |
| Constraints | 1 <= nums.length <= 100000, k can be larger than n and should be reduced modulo n first. |
| Requirements | The rotation must be performed in place; the ideal solution uses no extra array at all. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Index arithmetic for direct placement, further reduced to the three reversal trick for an in place rotation. |
| Difficulty | Intermediate |
| Tags | Arrays |
| Interview Focus | Recognizing that rotation is equivalent to a sequence of full and partial reversals, which removes the need for any extra array. |

---

## 3. Understand the Problem

Given an array **nums** and an integer **k**, rotate the array to the right by k steps, in place, so the last k elements wrap around to the front while everything else shifts right.

> **Analogy: A Rotating Display Case**
> 
> Like a rotating display case in a shop window: pushing it a few steps moves everything along in the same direction, and whatever falls off the visible end simply reappears at the start.

![](../images/rotate-array/1784664070906-902788703.png)

*Every element shifts right by k positions, wrapping around at the end*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 4, 5, 6, 7], k = 3

| Step | Result | Why |
|---|---|---|
| Last 3 elements (5, 6, 7) move to the front | [5, 6, 7, ...] | a right rotation by k always brings the final k values to the front |
| Remaining elements (1, 2, 3, 4) follow | [5, 6, 7, 1, 2, 3, 4] | everything else keeps its original relative order after the wrapped block |
| Answer | [5, 6, 7, 1, 2, 3, 4] | combining both pieces gives the final rotated array |

### Example: nums = [-1, -100, 3, 99], k = 2

| Step | Result | Why |
|---|---|---|
| Last 2 elements (3, 99) move to the front | [3, 99, ...] | a right rotation by k always brings the final k values to the front |
| Remaining elements (-1, -100) follow | [3, 99, -1, -100] | everything else keeps its original relative order after the wrapped block |
| Answer | [3, 99, -1, -100] | combining both pieces gives the final rotated array |

### Edge case: k equals the array length

When k is a multiple of the array's length, every element rotates all the way back to its own original position, so the array is **unchanged**.

---

## 5. How Should We Think?

It helps to ask what a right rotation by k actually does to each individual index, rather than thinking of it only as a whole array operation.

> 💡 **How Should We Think?**
> 
> Observation 1: The most literal reading, "shift everything right by one, k times", is correct but repeats almost identical work on every single step, since nearly the whole array moves again and again.  
>   
> Observation 2: Every element at index i has one specific final destination, index (i plus k) modulo n, so computing that destination directly and placing the value there once removes the repeated shifting entirely.  
>   
> Observation 3: But a fresh result array still costs O(n) extra space. Reverse-a-string already showed that reversing a sequence in place needs only a two pointer swap from both ends, no extra storage at all.  
>   
> Observation 4: A right rotation by k is exactly equivalent to three such in place reversals in sequence, reverse everything, then reverse the first k elements, then reverse the remaining n minus k elements, turning a rotation into pure reversal with zero extra array.

Recognizing rotation as "three reversals in disguise" is what turns an O(n) extra space solution into a true O(1) extra space one, by reusing the same in place reversal idea from simpler string and array problems.

---

## 6. Brute Force Solution

Rotate the entire array one step at a time, repeating k times (after first reducing k modulo the array length, since a full rotation of length n changes nothing).

### Step by step algorithm

- Reduce k modulo the array length, since rotating by the full length changes nothing.
- Repeat k times: take the last element off the array and reinsert it at the front.

**python**

```python
def rotate(nums, k):
    n = len(nums)
    k %= n                                                  # rotating by a full length changes nothing
    for _ in range(k):                                        # repeat one single step rotation k times
        last = nums.pop()
        nums.insert(0, last)


if __name__ == "__main__":
    nums = [1, 2, 3, 4, 5, 6, 7]
    rotate(nums, 3)
    print(nums)
```

**java**

```java
import java.util.*;

public class Main {
    void rotate(int[] nums, int k) {
        int n = nums.length;
        k %= n;                                                    // rotating by a full length changes nothing
        for (int step = 0; step < k; step++) {                       // repeat one single step rotation k times
            int last = nums[n - 1];
            for (int i = n - 1; i > 0; i--) {
                nums[i] = nums[i - 1];
            }
            nums[0] = last;
        }
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 4, 5, 6, 7};
        Main solution = new Main();
        solution.rotate(nums, 3);
        System.out.println(Arrays.toString(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rotate(vector<int>& nums, int k) {
    int n = (int)nums.size();
    k %= n;                                                     // rotating by a full length changes nothing
    for (int step = 0; step < k; step++) {                        // repeat one single step rotation k times
        int last = nums[n - 1];
        for (int i = n - 1; i > 0; i--) {
            nums[i] = nums[i - 1];
        }
        nums[0] = last;
    }
}

int main() {
    vector<int> nums = {1, 2, 3, 4, 5, 6, 7};
    rotate(nums, 3);
    for (int val : nums) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- k is reduced modulo n first, since any multiple of a full rotation leaves the array exactly as it started.
- Each single step rotation shifts every element right by exactly one position, moving the freed last element to the front.
- Repeating this single step k times reaches the correct final rotation, but redoes nearly the same full array shift on every repetition.

---

## 7. Analyze the Brute Force

Each single step rotation correctly moves every element one position to the right, so repeating it k times produces the correct final rotation.

> **Time and Space Complexity**
> 
> **Time:** O(n times k), since every one of the k single step rotations shifts all n elements.  
> **Space:** O(1) extra, the array is shifted in place.

**Limitation:** shifting the whole array by one position, k separate times, redoes almost all of the same work over and over instead of placing every element directly at its final position in one pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: repeating a full array shift k separate times touches almost every element k times over, instead of once.  
>   
> What direct placement fixes: every element at index i belongs at exactly index (i plus k) modulo n in the final array, so writing it there directly, in a single pass into a fresh array, needs each element touched only once.  
>   
> Can the extra array be avoided: yes, since a right rotation by k is mathematically identical to reversing the whole array, then reversing its first k elements, then reversing its remaining elements.  
>   
> The core idea: direct placement removes the repeated shifting first, and the three reversal trick then removes the extra array on top of that, using the same in place two pointer swap idea from simpler reversal problems.

Every element at index i belongs at index (i plus k) modulo n in the rotated array. Instead of shifting step by step, build a new array and place every value directly at its final computed position in a single pass, then copy that new array back over the original.

---

## 9. Optimized Solution

Compute each element's final position directly and place it there in one pass.

### Dry run for nums = [1, 2, 3, 4, 5, 6, 7], k = 3

| Original index | Value | New index ((i + k) mod n) |
|---|---|---|
| 0 | 1 | 3 |
| 1 | 2 | 4 |
| 4 | 5 | 0 |
| 6 | 7 | 2 |

![](../images/rotate-array/1784664072555-405235285.png)

*Optimized: place every value directly at its final rotated position*

**python**

```python
def rotate(nums, k):
    n = len(nums)
    k %= n
    result = [0] * n
    for i in range(n):
        result[(i + k) % n] = nums[i]                          # place directly at the final rotated position
    for i in range(n):
        nums[i] = result[i]                                       # copy back into the original array


if __name__ == "__main__":
    nums = [1, 2, 3, 4, 5, 6, 7]
    rotate(nums, 3)
    print(nums)
```

**java**

```java
import java.util.*;

public class Main {
    void rotate(int[] nums, int k) {
        int n = nums.length;
        k %= n;
        int[] result = new int[n];
        for (int i = 0; i < n; i++) {
            result[(i + k) % n] = nums[i];                              // place directly at the final rotated position
        }
        System.arraycopy(result, 0, nums, 0, n);                         // copy back into the original array
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 4, 5, 6, 7};
        Main solution = new Main();
        solution.rotate(nums, 3);
        System.out.println(Arrays.toString(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rotate(vector<int>& nums, int k) {
    int n = (int)nums.size();
    k %= n;
    vector<int> result(n);
    for (int i = 0; i < n; i++) {
        result[(i + k) % n] = nums[i];                                // place directly at the final rotated position
    }
    nums = result;                                                    // copy back into the original array
}

int main() {
    vector<int> nums = {1, 2, 3, 4, 5, 6, 7};
    rotate(nums, 3);
    for (int val : nums) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why This Works

This works because rotating right by k is defined as sending every value at index i to index (i plus k) modulo n, so computing that formula once per element and writing directly into a fresh array reproduces the exact same final arrangement as repeated shifting, without any repeated work.

| Case | What Happens | Result |
|---|---|---|
| An index near the end of the array, plus k, exceeds n | The modulo operation wraps it back around to the front | Elements correctly wrap from the end of the array to the beginning |
| Every index from 0 to n minus 1 is visited once | Each value is written to its own unique final index | The result array is a complete, correctly rotated copy after a single pass |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass to place every element and one to copy back.  
> **Space:** O(n), for the separate result array.

---

## 10. Further Optimization: Three Reversals, In Place

Rotating to the right by k is equivalent to reversing the whole array, then reversing just the first k elements, and finally reversing the remaining n minus k elements. This produces the exact same result using no extra array at all, only in place reversals.

### Dry run for nums = [1, 2, 3, 4, 5, 6, 7], k = 3

| Step | Array state |
|---|---|
| Reverse the whole array | [7, 6, 5, 4, 3, 2, 1] |
| Reverse the first k = 3 elements | [5, 6, 7, 4, 3, 2, 1] |
| Reverse the remaining n minus k = 4 elements | [5, 6, 7, 1, 2, 3, 4] |

![](../images/rotate-array/1784664074178-986950217.png)

*Further optimization: three in place reversals produce the rotation with no extra array*

**python**

```python
def rotate(nums, k):
    n = len(nums)
    k %= n

    def reverse(left, right):
        while left < right:
            nums[left], nums[right] = nums[right], nums[left]
            left += 1
            right -= 1

    reverse(0, n - 1)                                       # reverse the whole array
    reverse(0, k - 1)                                        # reverse the first k elements
    reverse(k, n - 1)                                         # reverse the remaining elements


if __name__ == "__main__":
    nums = [1, 2, 3, 4, 5, 6, 7]
    rotate(nums, 3)
    print(nums)
```

**java**

```java
import java.util.*;

public class Main {
    void rotate(int[] nums, int k) {
        int n = nums.length;
        k %= n;
        reverse(nums, 0, n - 1);                                   // reverse the whole array
        reverse(nums, 0, k - 1);                                    // reverse the first k elements
        reverse(nums, k, n - 1);                                     // reverse the remaining elements
    }

    void reverse(int[] nums, int left, int right) {
        while (left < right) {
            int temp = nums[left];
            nums[left] = nums[right];
            nums[right] = temp;
            left++;
            right--;
        }
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 4, 5, 6, 7};
        Main solution = new Main();
        solution.rotate(nums, 3);
        System.out.println(Arrays.toString(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void reverseRange(vector<int>& nums, int left, int right) {
    while (left < right) {
        swap(nums[left], nums[right]);
        left++;
        right--;
    }
}

void rotate(vector<int>& nums, int k) {
    int n = (int)nums.size();
    k %= n;
    reverseRange(nums, 0, n - 1);                                // reverse the whole array
    reverseRange(nums, 0, k - 1);                                 // reverse the first k elements
    reverseRange(nums, k, n - 1);                                  // reverse the remaining elements
}

int main() {
    vector<int> nums = {1, 2, 3, 4, 5, 6, 7};
    rotate(nums, 3);
    for (int val : nums) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Code walkthrough

- Reversing the entire array first flips every element's relative order, including sending the elements that should end up at the front to the very front, but backward.
- Reversing just the first k elements of that flipped array un-reverses them back into their correct relative order, since they were only flipped by the first step.
- Reversing the remaining n minus k elements does the same correction for the second segment, leaving the whole array in its final correctly rotated order using only in place swaps.

> **Time and Space Complexity**
> 
> **Time:** O(n), three reversals that together touch each element a constant number of times.  
> **Space:** O(1), everything happens in place with no extra array.

---

## 11. Complexity Comparison

| Solution | Time | Space | In Place | Interview Recommendation |
|---|---|---|---|---|
| Brute force (one step at a time) | O(n times k) | O(1) extra | Yes, but very slow for large k | Correct, but far too slow whenever k is close to n. |
| Optimized (direct placement) | O(n) | O(n) extra | No, needs a separate result array | A clean, easy to explain O(n) solution. |
| Further optimized (three reversals) | O(n) | O(1) extra | Yes, true in place rotation | The strongest answer, the one most interviewers want to see. |

---

## 12. Key Takeaways

The three reversal trick used in the further round is a general technique for in place rotation, and shows up again in string rotation and word reordering problems, not just this exact one.

### Common Mistakes

- Forgetting to reduce k modulo n first, which can cause far more rotation steps than necessary or index errors in the direct placement approach.
- Reversing the wrong two segments, or reversing them in the wrong order, in the three reversal approach.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equal to 0, or a multiple of the array length | The array is left unchanged. |
| A single element array | Trivially unaffected by any rotation. |

### Interview Tips

Present the direct placement approach first since it is the most intuitive O(n) time, O(n) space solution, then offer the three reversal trick as the in place follow up.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this without extra space"**, think: the three reversal trick, reverse the whole array, then each of the two segments.  
> If the interviewer says **"what if k is much larger than n"**, think: reduce k modulo n first, since a full rotation changes nothing.  
> If the interviewer says **"why do three reversals equal one rotation"**, think: the first reversal flips everything, and the next two reversals correct each segment's internal order back to normal.

### Interview Follow-up Questions

- Why does reversing the whole array, then each of its two segments, reproduce a right rotation exactly?
- How would you adapt this approach to rotate the array to the left instead of to the right?
- What changes if k could be negative?
- How would you rotate a singly linked list by k nodes instead of an array?
- How would this approach change if the array were extremely large and stored across multiple machines?

### Pattern Connections

- Reverse a String, whose two pointer in place reversal is the exact building block reused three times here.
- Product of Array Except Self, whose prefix and suffix passes show the same "precompute a direct formula instead of repeating work" instinct applied to a different operation.
- Any array or string problem asking for an in place transformation with O(1) extra space, where decomposing the operation into a sequence of reversals or swaps is often the key insight.

> **Complexity Summary**
> 
> Brute force: O(n times k) time, O(1) space. Optimized: O(n) time, O(n) space. Further optimized (three reversals): O(n) time, O(1) space.

---

## 13. Final Summary

- **Pattern:** index arithmetic for direct placement, further reduced to the three reversal trick for an in place rotation.
- **Core Idea:** a right rotation by k sends every value at index i to index (i plus k) modulo n, and this exact rearrangement can also be produced with zero extra space by reversing the whole array and then each of its two segments.
- **Time:** O(n times k) for the brute force, O(n) for both optimized versions.
- **Space:** O(1) extra for the brute force, O(n) extra for direct placement, O(1) extra for the three reversal trick.
- **Most Important Observation:** a rotation can be decomposed into a small, fixed sequence of in place reversals, removing the need for any extra array entirely.
- **Interview Difficulty:** direct placement is easy to derive; proving why three reversals reproduce a rotation is what shows real algorithmic insight.
- **One line memory trick:** reverse it all, then reverse each half back into place.

---

# Practice in the code editor

## Problem

Given an integer array nums, rotate the array to the right by k steps, where k is non-negative.

One step to the right moves every element one position to the right and moves the last element to the front. After k steps, the element at index i ends up at index (i + k) mod n, where n is the length of nums. Since rotating by n steps gives back the original array, only k mod n matters, and k may be larger than n. When k mod n is 0 the array does not change.

Follow up: try to come up with as many solutions as you can; there are at least three different ways to solve this problem. Could you do it in-place with O(1) extra space? One way is to reverse the whole array, then reverse the first k mod n elements, then reverse the rest.

Input format: the first line contains two integers n and k. The second line contains the n integers of nums, separated by spaces.

Output format: print the rotated array on one line, with elements separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,4,5,6,7], k = 3
Output: [5,6,7,1,2,3,4]
```

Rotate 1 step to the right: [7,1,2,3,4,5,6]. Rotate 2 steps: [6,7,1,2,3,4,5]. Rotate 3 steps: [5,6,7,1,2,3,4].
**Example 2**

```
Input:  nums = [-1,-100,3,99], k = 2
Output: [3,99,-1,-100]
```

Rotate 1 step to the right: [99,-1,-100,3]. Rotate 2 steps: [3,99,-1,-100].
**Example 3**

```
Input:  nums = [1,2], k = 3
Output: [2,1]
```

k = 3 is larger than n = 2. Rotating 3 steps is the same as rotating 3 mod 2 = 1 step, which gives [2,1].

## Constraints

- `1 <= nums.length <= 10^5`
- `-2^31 <= nums[i] <= 2^31 - 1`
- `0 <= k <= 10^5`

## Hints

<details><summary>Hint 1</summary>

If k is larger than the array length, only k modulo the array length actually matters, since a full rotation brings everything back to where it started.

</details>

<details><summary>Hint 2</summary>

The last k elements need to move to the front, in order, and everything else shifts right by k positions.

</details>

<details><summary>Hint 3</summary>

A neat in-place way to achieve this without extra space is three reversals: reverse the whole array, then reverse the first k elements, then reverse the remaining elements, the same reversal trick used for reversing a string.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print nums after rotating it to the right by k steps, space-separated.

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
        int k = sc.nextInt();
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print nums after rotating it to the right by k steps, space-separated.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print nums after rotating it to the right by k steps, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print nums after rotating it to the right by k steps, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
7 3
1 2 3 4 5 6 7
```

Expected output:

```
5 6 7 1 2 3 4
```
**Test 2**

Input:

```
4 2
-1 -100 3 99
```

Expected output:

```
3 99 -1 -100
```

