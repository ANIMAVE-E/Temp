# Move Zeroes

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: arrays, two-pointers · Category: Arrays

> Brute force to optimized: a separate result array versus in place two pointer swapping.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/move-zeroes  
Code editor: https://algorithmxlr8.io/solve-dsa/move-zeroes

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums, move all zeros to the end of the array while keeping the relative order of the non-zero elements the same. This must be done in place, without making a copy of the array.

![](../images/move-zeroes/1784797008378-781038343.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given nums, rearrange it in place so every zero ends up after every non-zero value, with the non-zero values keeping their original relative order. |
| Input | nums, an array of integers. |
| Output | Nothing is returned, nums itself is modified so zeros are pushed to the end. |
| Constraints | 1 <= nums.length <= 10000, this problem explicitly requires an in place solution. |
| Requirements | This problem explicitly requires an in place modification; both preserving the relative order of the non-zero values and pushing every zero to the end are part of the correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | In place partitioning with two pointers, one scanning the whole array, the other tracking where the next qualifying element belongs. |
| Difficulty | Beginner |
| Tags | Arrays, Two Pointers |
| Interview Focus | Recognizing that an explicit in place requirement points toward a two pointer partitioning approach, not a hash structure, and that swapping (not overwriting) is what correctly leaves a zero behind at the position it moved from. |

---

## 3. Understand the Problem

Given an array of integers **nums**, move all zeros to the end of the array while keeping the relative order of the non-zero elements the same. This must be done in place, without making a copy of the array.

> **Analogy: Sorting a Line by Sending Absentees to the Back**
> 
> Picture a line of people where some are marked absent (the zeros). Walking down the line and pulling every present person forward, in the order they were already standing, naturally pushes every absent marker to the back without needing a second line to work from.

![](../images/move-zeroes/1784663522890-35161789.png)

*Non-zero values keep their order, zeros end up pushed to the back*

---

## 4. Understand with Examples

### Example: nums = [0, 1, 0, 3, 12]

| Step | Result |
|---|---|
| Non-zero values in original order | 1, 3, 12 |
| Zeros pushed to the end | 0, 0 |
| Answer | [1, 3, 12, 0, 0] |

### Example: nums = [0, 0, 1]

| Step | Result |
|---|---|
| Non-zero values in original order | 1 |
| Zeros pushed to the end | 0, 0 |
| Answer | [1, 0, 0] |

### Edge case: nums = [0, 0, 0]

When every element is already zero, there are no non-zero values to move forward, so the array stays **[0, 0, 0]**, unchanged.

---

## 5. How Should We Think?

Unlike Two Sum and Contains Duplicate, this problem carries an explicit in place requirement, which is worth treating as a direct hint about which family of technique actually applies here.

> 💡 **How Should We Think?**
> 
> Observation 1: An explicit in place requirement, just like Reverse a String earlier in this sheet, is a strong signal toward a two pointer approach, rather than a hash based one, since no extra structure is allowed to hold anything.  
>   
> Observation 2: A brute force that builds a separate result array gets every value right, but violates the actual constraint being tested, this is a case where the values are correct but the requirement itself is not met.  
>   
> Observation 3: Testing nums equal to [0, 1, 0, 3, 12], every non-zero value, in the order it is encountered, needs to land at the front of the array, at a position that only advances once a non-zero value has actually been placed there.  
>   
> Observation 4: Swapping the current element into that advancing insert position, rather than simply overwriting it, is what correctly leaves whatever was at the insert position, always a zero by that point, behind at the position it was swapped from, naturally pushing every zero toward the back with no extra step needed to move them there directly.

That reframing, from "collect non-zero values elsewhere" to "swap non-zero values forward in place", is what turns a values-correct-but-constraint-violating brute force into the intended solution.

---

## 6. Brute Force Solution

Build a brand new array by first copying every non-zero value across in its original order, then filling the remaining slots with zeros, and finally copying that new array back over the original.

### Step by step algorithm

- Create an empty result array of the same length.
- Walk through nums, appending every non-zero value to the result array in order.
- Fill the remaining slots of the result array with zeros.
- Copy the result array back into nums.

**python**

```python
def move_zeroes(nums):
    result = []
    for num in nums:                                        # collect every non-zero value, in order
        if num != 0:
            result.append(num)
    zero_count = len(nums) - len(result)
    result.extend([0] * zero_count)                          # fill the rest with zeros
    for i in range(len(nums)):
        nums[i] = result[i]                                     # copy back into the original array


if __name__ == "__main__":
    nums = [0, 1, 0, 3, 12]
    move_zeroes(nums)
    print(nums)
```

**java**

```java
import java.util.*;

public class Main {
    void moveZeroes(int[] nums) {
        List<Integer> result = new ArrayList<>();
        for (int num : nums) {                                    // collect every non-zero value, in order
            if (num != 0) result.add(num);
        }
        int zeroCount = nums.length - result.size();
        for (int i = 0; i < zeroCount; i++) result.add(0);         // fill the rest with zeros
        for (int i = 0; i < nums.length; i++) {
            nums[i] = result.get(i);                                 // copy back into the original array
        }
    }

    public static void main(String[] args) {
        int[] nums = {0, 1, 0, 3, 12};
        Main solution = new Main();
        solution.moveZeroes(nums);
        System.out.println(Arrays.toString(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void moveZeroes(vector<int>& nums) {
    vector<int> result;
    for (int num : nums) {                                     // collect every non-zero value, in order
        if (num != 0) result.push_back(num);
    }
    int zeroCount = (int)nums.size() - (int)result.size();
    for (int i = 0; i < zeroCount; i++) result.push_back(0);    // fill the rest with zeros
    for (int i = 0; i < (int)nums.size(); i++) {
        nums[i] = result[i];                                       // copy back into the original array
    }
}

int main() {
    vector<int> nums = {0, 1, 0, 3, 12};
    moveZeroes(nums);
    cout << "[";
    for (int i = 0; i < (int)nums.size(); i++) {
        cout << nums[i];
        if (i + 1 < (int)nums.size()) cout << ", ";
    }
    cout << "]" << endl;
    return 0;
}
```

### Why the code is written this way

- Non-zero values are collected into a separate list first, since their exact count is not known in advance and the result array is easiest to build incrementally.
- The number of zeros needed is derived by subtracting the count of non-zero values from the total length, rather than counting zeros in a separate pass.
- A final explicit copy step writes the fully assembled result back into nums, since the problem requires nums itself, not a new array, to end up correct.

---

## 7. Analyze the Brute Force

This preserves the relative order of the non-zero values and places every zero at the end, so it is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n), for the two passes (build the result, then copy it back).  
> **Space:** O(n), for the separate result array.

**Limitation:** the problem explicitly asks for this to be done in place, and building an entirely separate array defeats that requirement even though the final values end up correct.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the separate array works but is disqualified: it produces the exact right values, but the problem specifically forbids using extra space proportional to the input, which this approach directly violates.  
>   
> What actually needs to happen instead: every non-zero value needs to move directly within nums itself to its correct final position, with nothing copied anywhere else.  
>   
> Can two pointers track this directly: yes, one pointer scans every element, and a second pointer marks the next position a non-zero value should occupy, advancing only when one is actually placed there.  
>   
> Why swap instead of simply overwrite: overwriting would destroy whatever value already sat at the insert position, while swapping correctly relocates it, and since everything at or before the insert position other than the just-placed value is guaranteed to be zero, that swap is always safe.  
>   
> The core idea: scan the array once, and every time a non-zero value is found, swap it into the advancing insert position.

Rearrange the array directly instead of copying it. Keep an insert position pointer starting at the front, and walk through the array with a second pointer. Every time a non-zero value is found, swap it into the insert position and advance the insert position. Because every non-zero value gets pulled forward in order, the zeros are naturally left behind and end up pushed toward the back, with no separate array needed.

---

## 9. Optimized Solution

Use two pointers: one walking through the whole array, and one tracking where the next non-zero value should be placed.

### Dry run for nums = [0, 1, 0, 3, 12]

| Scan index | Value | Insert position before | Action | Array after |
|---|---|---|---|---|
| 0 | 0 | 0 | zero, skip | [0, 1, 0, 3, 12] |
| 1 | 1 | 0 | swap into position 0 | [1, 0, 0, 3, 12] |
| 2 | 0 | 1 | zero, skip | [1, 0, 0, 3, 12] |
| 3 | 3 | 1 | swap into position 1 | [1, 3, 0, 0, 12] |
| 4 | 12 | 2 | swap into position 2 | [1, 3, 12, 0, 0] |

![](../images/move-zeroes/1784663524437-365732412.png)

*Optimized: swap every non-zero value into the insert position as it is found*

**python**

```python
def move_zeroes(nums):
    insert_pos = 0                                          # where the next non-zero value should land
    for i in range(len(nums)):
        if nums[i] != 0:
            nums[insert_pos], nums[i] = nums[i], nums[insert_pos]  # swap the non-zero value forward
            insert_pos += 1


if __name__ == "__main__":
    nums = [0, 1, 0, 3, 12]
    move_zeroes(nums)
    print(nums)
```

**java**

```java
import java.util.*;

public class Main {
    void moveZeroes(int[] nums) {
        int insertPos = 0;                                        // where the next non-zero value should land
        for (int i = 0; i < nums.length; i++) {
            if (nums[i] != 0) {
                int temp = nums[insertPos];
                nums[insertPos] = nums[i];                              // swap the non-zero value forward
                nums[i] = temp;
                insertPos++;
            }
        }
    }

    public static void main(String[] args) {
        int[] nums = {0, 1, 0, 3, 12};
        Main solution = new Main();
        solution.moveZeroes(nums);
        System.out.println(Arrays.toString(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void moveZeroes(vector<int>& nums) {
    int insertPos = 0;                                         // where the next non-zero value should land
    for (int i = 0; i < (int)nums.size(); i++) {
        if (nums[i] != 0) {
            swap(nums[insertPos], nums[i]);                          // swap the non-zero value forward
            insertPos++;
        }
    }
}

int main() {
    vector<int> nums = {0, 1, 0, 3, 12};
    moveZeroes(nums);
    cout << "[";
    for (int i = 0; i < (int)nums.size(); i++) {
        cout << nums[i];
        if (i + 1 < (int)nums.size()) cout << ", ";
    }
    cout << "]" << endl;
    return 0;
}
```

### Why This Works

This works because everything at or before the insert position, aside from the value about to be swapped in, is guaranteed to already be zero, since the insert position only ever advances when a real value has just been placed there; swapping, rather than overwriting, means whatever sat at the insert position before, always a zero, is relocated to where the non-zero value used to be, rather than simply lost, so the total count of zeros and non-zero values is preserved throughout the entire scan.

| Case | What Happens | Result |
|---|---|---|
| The current element is zero | Nothing is swapped, the scan simply continues | The zero stays exactly where it is for now, to be pushed back later as other values pass it |
| The current element is non-zero | It is swapped into the insert position, which then advances by one | The non-zero value moves to its correct, order-preserving position, and a zero takes its old place |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant work per element.  
> **Space:** O(1), everything is rearranged directly inside the original array.

---

## 10. Further Optimization: Skipping the No Op Swap

Until the very first zero is encountered, the insert position and the scan position are exactly the same index, so every swap before that point trades an element with itself, a wasted operation. Checking whether the two positions actually differ before swapping skips these no op swaps entirely.

### Dry run for nums = [1, 2, 0, 3]

| Scan index | Value | Insert position | Same position | Action |
|---|---|---|---|---|
| 0 | 1 | 0 | yes | skip the swap, just advance |
| 1 | 2 | 1 | yes | skip the swap, just advance |
| 2 | 0 | 2 | not applicable | zero, skip entirely |
| 3 | 3 | 2 | no | swap needed, positions differ |

![](../images/move-zeroes/1784663526461-60637874.png)

*Further optimization: only swap once the insert position has actually fallen behind*

**python**

```python
def move_zeroes(nums):
    insert_pos = 0
    for i in range(len(nums)):
        if nums[i] != 0:
            if insert_pos != i:                               # only swap once the positions have actually diverged
                nums[insert_pos], nums[i] = nums[i], nums[insert_pos]
            insert_pos += 1


if __name__ == "__main__":
    nums = [1, 2, 0, 3]
    move_zeroes(nums)
    print(nums)
```

**java**

```java
import java.util.*;

public class Main {
    void moveZeroes(int[] nums) {
        int insertPos = 0;
        for (int i = 0; i < nums.length; i++) {
            if (nums[i] != 0) {
                if (insertPos != i) {                                // only swap once the positions have actually diverged
                    int temp = nums[insertPos];
                    nums[insertPos] = nums[i];
                    nums[i] = temp;
                }
                insertPos++;
            }
        }
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 0, 3};
        Main solution = new Main();
        solution.moveZeroes(nums);
        System.out.println(Arrays.toString(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void moveZeroes(vector<int>& nums) {
    int insertPos = 0;
    for (int i = 0; i < (int)nums.size(); i++) {
        if (nums[i] != 0) {
            if (insertPos != i) {                                  // only swap once the positions have actually diverged
                swap(nums[insertPos], nums[i]);
            }
            insertPos++;
        }
    }
}

int main() {
    vector<int> nums = {1, 2, 0, 3};
    moveZeroes(nums);
    cout << "[";
    for (int i = 0; i < (int)nums.size(); i++) {
        cout << nums[i];
        if (i + 1 < (int)nums.size()) cout << ", ";
    }
    cout << "]" << endl;
    return 0;
}
```

### Code walkthrough

- The scan and insert position indices stay identical for as long as every element examined so far has been non-zero, since the insert position advances in lockstep with the scan in that case.
- A simple equality check between the two positions detects exactly this situation, and skips a swap that would only trade a value with itself.
- Once the first zero has been passed, the insert position permanently falls behind the scan position, and every subsequent non-zero value genuinely needs a real swap to move forward.

> **Time and Space Complexity**
> 
> **Time:** O(n), the same asymptotic bound, now with fewer wasted swaps in practice.  
> **Space:** O(1), unchanged.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (separate result array) | O(n) | O(n), for the result array | Non-zero values keep their original relative order | Correct values, but directly violates the explicit in place requirement. |
| Optimized (two pointer swap) | O(n) | O(1) | Non-zero values keep their original relative order | The intended answer, meets the in place requirement with the same time complexity. |
| Further optimized (skip no op swaps) | O(n) | O(1) | Non-zero values keep their original relative order | Same complexity class, fewer wasted operations in practice. |

---

## 12. Key Takeaways

This is the standard in place partitioning pattern: an insert position pointer tracks where the next qualifying element belongs, while a second pointer scans the whole array, which reappears in many "rearrange this array in place" style problems.

### Common Mistakes

- Overwriting values with a plain assignment instead of a swap, which loses whatever non-zero value used to sit at the insert position.
- Forgetting that the relative order of non-zero elements must be preserved, not just that zeros end up last.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An array of all zeros | Should remain completely unchanged. |
| An array with no zeros at all | The insert position and scan position stay equal throughout, so no real swaps happen. |

### Interview Tips

Explicitly name the pattern as "in place partitioning around a condition", since the exact same two pointer shape solves other problems like partitioning even and odd numbers or partitioning around a pivot.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this in place"**, think: an insert position pointer and a scan pointer, swapping qualifying elements forward.  
> If the interviewer says **"why swap instead of overwrite"**, think: overwriting would destroy the value already at the insert position, swapping relocates it instead.  
> If the interviewer says **"can you reduce wasted work"**, think: skip the swap entirely whenever the insert position and scan position are still the same index.

### Interview Follow-up Questions

- Why does an explicit in place requirement point toward a two pointer approach rather than a hash based one?
- How would you adapt this same insert-position pattern to partition an array around a general condition, such as separating even numbers from odd ones?
- Can you solve this using a single pointer and no swapping at all, by tracking only where to write zeros afterward?
- How would this approach change if you needed to move zeros to the front instead of the end?
- How would you adapt this technique to the Dutch National Flag problem, partitioning into three groups instead of two?

### Pattern Connections

- Reverse a String, whose explicit in place requirement similarly pointed directly toward a two pointer technique.
- Sort Colors (the Dutch National Flag problem), which extends this same insert-position partitioning idea to three groups instead of two.
- Remove Element and Remove Duplicates from Sorted Array, which reuse this identical scan-and-insert-position technique for different removal conditions.
- Any "rearrange this array in place around a condition" problem, where a slow scanning pointer and a faster insert position pointer is almost always the right shape.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space. Optimized: O(n) time, O(1) space. Further optimized: O(n) time, O(1) space, with fewer wasted no-op swaps.

---

## 13. Final Summary

- **Pattern:** in place partitioning with two pointers, one scanning the whole array, the other tracking where the next qualifying element belongs.
- **Core Idea:** scan the array once, swapping every non-zero value into an advancing insert position, so zeros are naturally left behind and pushed toward the back with no extra array needed.
- **Time:** O(n) for all three versions.
- **Space:** O(n) for the brute force, O(1) for both the optimized and further optimized versions.
- **Most Important Observation:** an explicit in place requirement is a strong signal toward two pointer partitioning, the same lesson already seen with Reverse a String.
- **Interview Difficulty:** easy to produce correct values with a separate array; recognizing that swapping, not overwriting, is what satisfies the in place requirement is what shows real understanding.
- **One line memory trick:** scan with one pointer, swap non-zero values into an advancing insert position, zeros get left behind automatically.

---

# Practice in the code editor

## Problem

Given an integer array nums, move all 0's to the end of it while maintaining the relative order of the non-zero elements.

Note that you must do this in-place without making a copy of the array.

The non-zero elements must keep the order in which they appear in the original array, and all the zeros must end up in the last positions of the array. The number of zeros does not change. If the array has no zeros, or contains only zeros, it stays exactly as it is. Negative numbers are non-zero and are treated like any other non-zero value.

Follow up: Could you minimize the total number of operations done?

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print the n elements of nums after moving the zeros, space-separated on a single line.

## Examples

**Example 1**

```
Input:  nums = [0,1,0,3,12]
Output: [1,3,12,0,0]
```

The non-zero elements 1, 3 and 12 keep their relative order and move to the front, and the two zeros move to the end.
**Example 2**

```
Input:  nums = [0]
Output: [0]
```

The array contains a single zero, so it stays unchanged.
**Example 3**

```
Input:  nums = [4,0,0,5,0,6]
Output: [4,5,6,0,0,0]
```

The non-zero elements 4, 5 and 6 keep their order at the front, followed by the three zeros.

## Constraints

- `1 <= nums.length <= 10^4`
- `-2^31 <= nums[i] <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Think of this as two separate tasks happening in one pass: writing every non-zero value forward in order, then filling whatever is left with zeroes.

</details>

<details><summary>Hint 2</summary>

Use a 'write pointer' that only advances when a non-zero value is placed, letting every non-zero value get compacted toward the front while preserving order.

</details>

<details><summary>Hint 3</summary>

Once every non-zero value has been placed, everything from the write pointer to the end of the array should simply become 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print nums after moving all zeroes to the end, preserving the
    // relative order of the non-zero elements, space-separated.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print nums after moving all zeroes to the end, preserving the
        // relative order of the non-zero elements, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print nums after moving all zeroes to the end, preserving the
    # relative order of the non-zero elements, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print nums after moving all zeroes to the end, preserving the
// relative order of the non-zero elements, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
5
0 1 0 3 12
```

Expected output:

```
1 3 12 0 0
```
**Test 2**

Input:

```
1
0
```

Expected output:

```
0
```
**Test 3**

Input:

```
3
1 2 3
```

Expected output:

```
1 2 3
```

