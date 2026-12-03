# Remove Duplicates from Sorted Array

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: arrays, two-pointers · Category: Two Pointers

> Brute force with an extra list versus the in place two pointer walk that needs no extra memory.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-duplicates-from-sorted-array  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-duplicates-from-sorted-array

## 1. Problem Statement

**Problem Summary:** nums is a sorted array. Remove the duplicate values in place so that each unique value appears only once, and the relative order of the unique values stays the same. Return k, the number of unique values. The first k slots of nums must hold these unique values in order.

![](../images/remove-duplicates-from-sorted-array/1786173444910-47205769.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, an array of integers already sorted in non decreasing order. |
| Output | An integer k, the count of unique values. The first k elements of nums must equal those unique values in order. |
| Constraint | The array must be modified in place. Extra space of O(1) is expected for a full score, though a simpler solution using more space is also valid to understand first. |
| Note | What sits in nums after index k does not matter and is never checked. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Two pointer, one pointer marks the write position for unique values, the other pointer scans the array looking for the next new value. |
| Difficulty | Beginner |
| Tags | Arrays, Two Pointers |
| Interview Focus | Doing the removal in place without any extra array, since the array is already sorted and duplicates always sit next to each other. |

---

## 3. Understand the Problem

Since nums is already sorted, every duplicate of a value sits right beside it. This means a duplicate can be spotted just by comparing a value with the value that came right before it. There is no need to search the whole array again for each value.

> **Imagine a sorted list of student roll numbers where a few roll numbers repeat by mistake. To build a clean attendance list, we simply walk down the list and write a roll number only when it is different from the one we wrote last. Since the list is sorted, repeats always sit together, so we never need to look far ahead or behind.**
> 
> Analogy: Marking Attendance Once

![](../images/remove-duplicates-from-sorted-array/1786173445872-447917867.png)

*Red cells are repeats, blue cells are the unique values we must keep*

---

## 4. Understand with Examples

### Example: nums equal to 1, 1, 2

| Step | Result |
|---|---|
| Keep first 1 | written value: 1 |
| Second 1 is same as last written, skip it | written value stays: 1 |
| 2 is different, write it | written values: 1 and 2 |
| Answer | k equals 2, nums becomes 1, 2, and one unused slot |

### Example: nums equal to 0, 0, 1, 1, 1, 2, 2, 3, 3, 4

| Step | Result |
|---|---|
| Unique values in order | 0, 1, 2, 3, 4 |
| Answer | k equals 5, nums becomes 0, 1, 2, 3, 4 followed by five unused slots |

### Edge case: nums equal to just [1]

A single element array has no duplicate to remove, so k is simply 1 and nums stays as it is.

---

## 5. How Should We Think?

The key detail that makes this problem simple is that nums is already sorted. That single fact changes everything about how we search for duplicates.

> 💡 **How Should We Think?**
> 
> Observation 1: In a sorted array, two equal values are always neighbours. So checking against only the previous value is enough to know if the current value is new.  
>   
> Observation 2: We do not need a separate data structure to remember what we have seen, because the last written value already tells us that.  
>   
> Observation 3: Since we write unique values back into the same array at earlier positions, and we always write at or before the position we are currently reading, we never overwrite a value before reading it.  
>   
> Observation 4: This gives a natural two pointer setup. One pointer, call it slow, marks the next free slot for a unique value. The other pointer, call it fast, scans ahead through every element.

![](../images/remove-duplicates-from-sorted-array/1786173446550-461734418.png)

*Two pointer idea, slow writes, fast scans*

Recognising that sorted order turns duplicate detection into a simple neighbour check is what leads directly to the two pointer solution.

---

## 6. Brute Force Solution

Build a new list, add a value to it only when it is different from the last value added, then copy this list back into nums.

### Step by step algorithm

- Create an empty list called unique.
- For each value in nums, add it to unique only if unique is empty or its last element is different from this value.
- Copy the values from unique back into the front of nums.
- Return the length of unique as k.

![](../images/remove-duplicates-from-sorted-array/1786173447334-628819781.png)

*Brute force, extra list then copy back*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int removeDuplicates(vector<int>& nums) {
    vector<int> uniqueVals;
    for (int val : nums) {
        if (uniqueVals.empty() || uniqueVals.back() != val) {
            uniqueVals.push_back(val);   // only keep the first copy of each value
        }
    }
    for (int i = 0; i < (int)uniqueVals.size(); i++) {
        nums[i] = uniqueVals[i];
    }
    return (int)uniqueVals.size();
}

int main() {
    vector<int> nums = {0,0,1,1,1,2,2,3,3,4};
    int k = removeDuplicates(nums);
    cout << "k = " << k << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    int removeDuplicates(int[] nums) {
        List<Integer> uniqueVals = new ArrayList<>();
        for (int val : nums) {
            if (uniqueVals.isEmpty() || uniqueVals.get(uniqueVals.size() - 1) != val) {
                uniqueVals.add(val);            // only keep the first copy of each value
            }
        }
        for (int i = 0; i < uniqueVals.size(); i++) {
            nums[i] = uniqueVals.get(i);
        }
        return uniqueVals.size();
    }

    public static void main(String[] args) {
        int[] nums = {0,0,1,1,1,2,2,3,3,4};
        Main solution = new Main();
        System.out.println("k = " + solution.removeDuplicates(nums));
    }
}
```

**python**

```python
def remove_duplicates(nums):
    unique_vals = []
    for val in nums:
        if not unique_vals or unique_vals[-1] != val:
            unique_vals.append(val)             # only keep the first copy of each value
    for i in range(len(unique_vals)):
        nums[i] = unique_vals[i]
    return len(unique_vals)


if __name__ == "__main__":
    nums = [0, 0, 1, 1, 1, 2, 2, 3, 3, 4]
    print("k =", remove_duplicates(nums))
```

### Why the code is written this way

- A value is added to unique only when it differs from the last value already stored there, which is what keeps only the first copy of every group of duplicates.
- The copy back step is simple and separate from the scanning step, which keeps the logic easy to follow even though it costs extra space.
- The final answer is just the size of unique, since that count already equals the number of distinct values.

---

## 7. Analyze the Brute Force

This correctly finds every unique value in order, since it only compares each value with the last one kept.

> **Note**
> 
> **Time:** O(n), a single scan plus a single copy back.  
> **Space:** O(n), for the extra unique list.

**Limitation:** the problem expects the removal to happen in place using close to no extra memory, and this solution uses a full extra list of size up to n.

---

## 8. Optimize the Solution

> 💡 **Why We Can Drop The Extra List**
> 
> Why the extra list is not needed: nums is already sorted, so a unique value only ever needs to be written at a position at or before where it currently sits. There is no risk of overwriting data we have not read yet.  
>   
> What changes: instead of writing into a new list, write directly back into nums itself, using a slow pointer for the next free write position.

Keep a slow pointer starting at index 0. Walk through the array with a fast pointer starting at index 1. Whenever nums at fast is different from nums at slow, move slow one step forward and copy the fast value into that slot.

---

## 9. Optimized Solution

The slow pointer always points at the last position that holds a confirmed unique value. The fast pointer looks ahead for the next value that is different from it.

### Dry run for nums equal to 0, 0, 1, 1, 1, 2, 2, 3, 3, 4

| fast | nums at fast | nums at slow | Action |
|---|---|---|---|
| 1 | 0 | 0 | same value, move fast only |
| 2 | 1 | 0 | different, slow becomes 1, write 1 at index 1 |
| 5 | 2 | 1 | different, slow becomes 2, write 2 at index 2 |
| 7 | 3 | 2 | different, slow becomes 3, write 3 at index 3 |
| 9 | 4 | 3 | different, slow becomes 4, write 4 at index 4 |

![](../images/remove-duplicates-from-sorted-array/1786173448319-781430140.png)

*In place walk, slow only steps forward on a new value*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int removeDuplicates(vector<int>& nums) {
    if (nums.empty()) return 0;
    int slow = 0;
    for (int fast = 1; fast < (int)nums.size(); fast++) {
        if (nums[fast] != nums[slow]) {
            slow++;
            nums[slow] = nums[fast];        // write the new value right after the last unique one
        }
    }
    return slow + 1;
}

int main() {
    vector<int> nums = {0,0,1,1,1,2,2,3,3,4};
    int k = removeDuplicates(nums);
    cout << "k = " << k << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int removeDuplicates(int[] nums) {
        if (nums.length == 0) return 0;
        int slow = 0;
        for (int fast = 1; fast < nums.length; fast++) {
            if (nums[fast] != nums[slow]) {
                slow++;
                nums[slow] = nums[fast];         // write the new value right after the last unique one
            }
        }
        return slow + 1;
    }

    public static void main(String[] args) {
        int[] nums = {0,0,1,1,1,2,2,3,3,4};
        Main solution = new Main();
        System.out.println("k = " + solution.removeDuplicates(nums));
    }
}
```

**python**

```python
def remove_duplicates(nums):
    if not nums:
        return 0
    slow = 0
    for fast in range(1, len(nums)):
        if nums[fast] != nums[slow]:
            slow += 1
            nums[slow] = nums[fast]          # write the new value right after the last unique one
    return slow + 1


if __name__ == "__main__":
    nums = [0, 0, 1, 1, 1, 2, 2, 3, 3, 4]
    print("k =", remove_duplicates(nums))
```

### Why This Works

The slow pointer only advances when a genuinely new value is found, so it always lands exactly one position past the last unique value written. Because nums is sorted, once we move past a value we will never see it again, so writing over old slots is always safe.

> **Note**
> 
> **Time:** O(n), a single pass with the fast pointer.  
> **Space:** O(1), only two pointers are used, no extra array.

---

## 10. Complexity Comparison

![](../images/remove-duplicates-from-sorted-array/1786173449100-69118556.png)

*Same result, two pointer needs no extra memory*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force, extra list | O(n) | O(n) | Fine to explain first, but should not be the final answer. |
| Two pointer, in place | O(n) | O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a clean first example of turning a sorted property into an in place two pointer technique, a pattern that repeats in many array problems that ask for removal or compacting.

### Common Mistakes

- Comparing the fast value with the array's very first element instead of with the value at slow.
- Forgetting to move slow before writing, which would overwrite the last confirmed unique value.
- Trying to remove elements with array deletion operations, which is not needed and not efficient here.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty array | Return 0 immediately, there is nothing to process. |
| All values same | k is 1, since only one unique value exists. |
| All values already unique | slow and fast move together the whole time, k equals the array length. |

### Interview Tips

Mention early that the array being sorted is what allows a simple neighbour check instead of a hash set. This shows the interviewer that the solution is chosen because of the specific constraint given, not just copied from memory.

> **Note**
> 
> If the interviewer asks **"what if the array were not sorted"**, think: a hash set would then be needed to know if a value has been seen before, since duplicates would no longer sit next to each other.

### Interview Follow-up Questions

- How would this change if each value were allowed to appear at most twice?
- How would you solve this if the array were not sorted?
- Can you do this without using the difference check against slow, using count of occurrences instead?

### Pattern Connections

- Move Zeroes and Remove Element, which use the exact same slow and fast pointer idea for compacting an array in place.
- Any problem that says remove or compact an already sorted array, where checking only the previous element is enough to detect a duplicate.

> **Note**
> 
> Brute force: O(n) time, O(n) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** two pointer, in place compacting of a sorted array.
- **Core Idea:** slow marks the next free write position, fast scans for the next value different from what slow currently holds.
- **Time:** O(n) for both the brute force and the optimized version.
- **Space:** O(n) for the brute force, O(1) for the optimized version.
- **Most Important Observation:** a sorted array means duplicates are always neighbours, so no extra memory is needed to detect them.
- **Interview Difficulty:** easy to state, the two pointer in place write is the small detail that separates a working solution from an optimal one.
- **One line memory trick:** slow writes, fast scans, move slow only when a new value shows up.

---

# Practice in the code editor

## Problem

Given an integer array nums sorted in non-decreasing order, remove the duplicates in-place such that each unique element appears only once. The relative order of the elements should be kept the same. Then return the number of unique elements in nums.

Consider the number of unique elements of nums to be k. To get accepted, you need to do the following things:
- Change the array nums such that the first k elements of nums contain the unique elements in the order they were present in nums initially.
- The remaining elements of nums after position k are not important, and neither is the size of nums.
- Return k.

You must do this by modifying the input array in-place with O(1) extra memory. Because nums is sorted, all copies of the same value sit next to each other, so a value is new exactly when it differs from the last value already kept. An array with a single element has k = 1.

Input format: the first line contains an integer n, the length of nums. The second line contains the n integers of nums, separated by spaces, in non-decreasing order.

Output format: print k on the first line. On the second line print the first k elements of nums after the removal, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [1,1,2]
Output: 2
1 2
```

Your function should return k = 2, with the first two elements of nums being 1 and 2. The second 1 is a duplicate of the first and is dropped. What is left beyond the returned k does not matter.
**Example 2**

```
Input:  nums = [0,0,1,1,1,2,2,3,3,4]
Output: 5
0 1 2 3 4
```

The distinct values in order are 0, 1, 2, 3 and 4, so k = 5 and the first five elements of nums become 0, 1, 2, 3, 4.
**Example 3**

```
Input:  nums = [-3,-3,-3,0,5]
Output: 3
-3 0 5
```

The three copies of -3 collapse into one, then 0 and 5 follow, so k = 3.

## Constraints

- `1 <= nums.length <= 3 * 10^4`
- `-100 <= nums[i] <= 100`
- `nums is sorted in non-decreasing order`

## Hints

<details><summary>Hint 1</summary>

Duplicates sit next to each other in a sorted array.

</details>

<details><summary>Hint 2</summary>

Keep a write pointer for the next unique slot.

</details>

<details><summary>Hint 3</summary>

Copy a value forward only when it differs from the last written one.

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
3
1 1 2
```

Expected output:

```
2
1 2
```

