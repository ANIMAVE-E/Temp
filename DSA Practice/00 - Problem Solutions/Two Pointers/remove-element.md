# Remove Element

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: two-pointers · Category: Two Pointers

> Brute force to optimized: a separate survivors array versus a write pointer versus swapping with the end.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-element  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-element

## 1. Problem Statement

Given an integer array **nums** and an integer **val**, remove every occurrence of val in place, and return the new length of the array after removal. The relative order of the remaining elements may change.

![](../images/remove-element/1784887097845-478760215.png)

*A write pointer keeps only the surviving elements, compacted directly into the front of the array*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array, and val, an integer to remove |
| Output | The new length after removing every occurrence of val in place; order of survivors may change |
| Goal | Do this in place, ideally in O(1) extra space and a single pass |
| Constraints | 0 <= nums.length <= 100, 0 <= nums[i], val <= 50 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Must modify the array in place; order of survivors does not matter | In-place partition: separate "keep" elements from "remove" elements without extra space |
| A separate array of survivors is not strictly needed | A single write pointer tracking where the next surviving element belongs |
| Order is completely unconstrained | Consider swap-with-end to minimize total writes when matches are rare, instead of shifting everything |

---

## 3. Understand the Problem

Given an integer array **nums** and an integer **val**, remove every occurrence of val in place, and return the new length of the array after removal. The relative order of the remaining elements may change.

> **Analogy: Clearing Out One Specific Item From a Shelf**
> 
> Like walking along a shelf of mixed items and pulling out every instance of one specific unwanted item, sliding the remaining items together to fill the gaps, without needing a second shelf to work from.

![](../images/remove-element/1784729340465-630432059.png)

*Remove every occurrence of a value in place, reporting how many elements remain*

---

## 4. Understand with Examples

### Example: nums = [3, 2, 2, 3], val = 3

| Step | Result | Why |
|---|---|---|
| Removing both 3s leaves 2 and 2 | in any order | Both occurrences of val (3) are removed; since order among survivors is unconstrained, [2, 2] in either order is valid |
| Answer | 2, with the first 2 elements being [2, 2] | The new length reflects exactly how many elements survive after removing every val |

### Example: nums = [0, 1, 2, 2, 3, 0, 4, 2], val = 2

| Step | Result | Why |
|---|---|---|
| Removing every 2 leaves 0, 1, 3, 0, 4 | in any order | All three occurrences of val (2) are removed, leaving the other 5 elements in any relative order |
| Answer | 5, with the first 5 elements being those values in some order | 5 elements survive out of the original 8 |

### Edge case: nums contains no occurrence of val at all

If val never appears in nums, nothing needs to change, and the new length is simply the **original length** of the array.

---

## 5. How Should We Think?

Before building any separate structure, notice the problem explicitly frees up a constraint most removal problems do not: the survivors' relative order does not need to be preserved, which opens up in-place techniques that would otherwise be impossible.

> 💡 **Building the Intuition**
> 
> Observation 1: Since only the final new-length prefix of the array needs to be correct, and everything past that point is irrelevant, there is no fundamental need for a second array at all, just a way to compact survivors toward the front of the same array.  
>   
> Observation 2: A write pointer, always trailing at or behind the read pointer, naturally achieves this compaction: every time a surviving, non-val, element is read, it is copied to the write position and the write pointer advances; every val is simply never copied anywhere, effectively deleted.  
>   
> Observation 3: Since survivor order is unconstrained, an even more surgical alternative exists: instead of shifting every element after a removed one forward by one position, which the write-pointer approach does implicitly over many steps, a matching element can be swapped directly with whatever currently sits at the very end of the still-being-considered range, and that range simply shrinks by one, needing just a single swap per match instead of a cascading shift.  
>   
> Observation 4: The swap-with-end approach trades a possibly very different final order for doing less total work specifically when matches are rare, since a shift-based approach's total cost scales with how many elements come after each match, while a swap's cost per match is always exactly one write, regardless of position.  
>   
> Whenever an array modification allows the survivors' relative order to change freely, look past the standard "shift everything after a hole" technique toward two sharper options: a trailing write pointer for simple linear compaction, or a swap-with-the-end technique that turns each removal into a single O(1) swap instead of a shift.

This progression, separate array, then write pointer, then swap with the end, mirrors a common theme across in-place array problems: relaxing an unnecessary constraint, like preserving order, each time unlocks a cheaper technique.

---

## 6. Brute Force Solution

Build a completely separate array containing only the elements that are not equal to val, then copy that array back over the original.

### Step by step algorithm

- Scan nums, collecting every element not equal to val into a new array.
- Copy the new array back into nums.
- Return the new array's length.

**python**

```python
def remove_element(nums, val):
    survivors = [x for x in nums if x != val]                 # builds a completely separate array
    for i in range(len(survivors)):
        nums[i] = survivors[i]
    return len(survivors)


if __name__ == "__main__":
    nums = [3, 2, 2, 3]
    k = remove_element(nums, 3)
    print(k, nums[:k])
```

**java**

```java
import java.util.*;

public class Main {
    int removeElement(int[] nums, int val) {
        List<Integer> survivors = new ArrayList<>();                    // builds a completely separate array
        for (int num : nums) {
            if (num != val) survivors.add(num);
        }
        for (int i = 0; i < survivors.size(); i++) nums[i] = survivors.get(i);
        return survivors.size();
    }

    public static void main(String[] args) {
        int[] nums = {3, 2, 2, 3};
        Main solution = new Main();
        int k = solution.removeElement(nums, 3);
        System.out.println(k + " " + Arrays.toString(Arrays.copyOfRange(nums, 0, k)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int removeElement(vector<int>& nums, int val) {
    vector<int> survivors;                                             // builds a completely separate array
    for (int num : nums) {
        if (num != val) survivors.push_back(num);
    }
    for (int i = 0; i < (int)survivors.size(); i++) nums[i] = survivors[i];
    return (int)survivors.size();
}

int main() {
    vector<int> nums = {3, 2, 2, 3};
    int k = removeElement(nums, 3);
    cout << k << " ";
    for (int i = 0; i < k; i++) cout << nums[i] << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- survivors is built by checking every element against val independently, since deciding whether to keep an element never depends on any other element's fate.
- The copy-back loop only writes as many positions as survivors actually has, since indices at or beyond that length are irrelevant to the problem's required output.
- The function returns the survivors count directly, since that count is the new length the problem asks for, independent of whatever values happen to remain in the untouched tail of nums.

---

## 7. Analyze the Brute Force

Every element not equal to val is correctly preserved, in order, so the result is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n), for the scan and the copy back.  
> **Space:** O(n), for the separate survivors array.

**Limitation:** building an entirely separate array is unnecessary. Since the relative order of survivors does not need to be preserved, the removal can happen directly within the original array using two pointers.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Building a whole separate array only to copy it right back into the original wastes exactly the extra space the copy-back step itself proves was never truly needed, since every value ultimately lands back in nums anyway. If the decision, "keep this element or not", is made while scanning nums itself, using one pointer to read and a second, slower-or-equal pointer to mark where the next kept element belongs, survivors can be compacted directly into the front of the same array, with no second array ever allocated. The read pointer always moves forward by one; the write pointer only moves forward when a value is actually kept, naturally leaving unwanted values overwritten or stranded past the final write position, exactly matching the requirement that only the new-length prefix needs to be correct.

Use a write pointer starting at the front of the array, and scan through with a read pointer. Whenever the current element is not equal to val, copy it to the write position and advance the write pointer. Elements equal to val are simply skipped and never copied anywhere, naturally getting overwritten or left behind past the final write position.

---

## 9. Optimized Solution

Two pointers: a read pointer scanning the whole array, and a write pointer tracking where the next surviving element belongs.

### Dry run for nums = [3, 2, 2, 3], val = 3

| Read index | Value | Action | Write pointer after | Why |
|---|---|---|---|---|
| 0 | 3 | equals val, skip | 0 | 3 matches val, so it is never copied anywhere and the write pointer does not advance |
| 1 | 2 | copy to index 0 | 1 | 2 does not match val, so it survives and is written to the current write position, advancing the pointer |
| 2 | 2 | copy to index 1 | 2 | Another surviving 2 is written to the next write position |
| 3 | 3 | equals val, skip | 2 | The final 3 also matches val and is skipped, leaving the write pointer at 2, the correct final length |

![](../images/remove-element/1784729342819-788973999.png)

*Optimized: a write pointer keeps only the surviving elements, skipping every match of val*

**python**

```python
def remove_element(nums, val):
    write = 0
    for read in range(len(nums)):
        if nums[read] != val:
            nums[write] = nums[read]                              # keep this surviving element
            write += 1
    return write


if __name__ == "__main__":
    nums = [3, 2, 2, 3]
    k = remove_element(nums, 3)
    print(k, nums[:k])
```

**java**

```java
import java.util.*;

public class Main {
    int removeElement(int[] nums, int val) {
        int write = 0;
        for (int read = 0; read < nums.length; read++) {
            if (nums[read] != val) {
                nums[write] = nums[read];                                  // keep this surviving element
                write++;
            }
        }
        return write;
    }

    public static void main(String[] args) {
        int[] nums = {3, 2, 2, 3};
        Main solution = new Main();
        int k = solution.removeElement(nums, 3);
        System.out.println(k + " " + Arrays.toString(Arrays.copyOfRange(nums, 0, k)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int removeElement(vector<int>& nums, int val) {
    int write = 0;
    for (int read = 0; read < (int)nums.size(); read++) {
        if (nums[read] != val) {
            nums[write] = nums[read];                                    // keep this surviving element
            write++;
        }
    }
    return write;
}

int main() {
    vector<int> nums = {3, 2, 2, 3};
    int k = removeElement(nums, 3);
    cout << k << " ";
    for (int i = 0; i < k; i++) cout << nums[i] << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass.  
> **Space:** O(1) extra, everything happens directly within the original array.

---

## 10. Further Optimization: Swap With the End When Matches Are Rare

When val is expected to occur rarely, shifting every subsequent element forward by one for each match, which is what the write pointer approach implicitly does over many iterations, does more copying than necessary. An alternative swaps a matching element directly with whatever is currently at the very end of the considered range, then shrinks that range by one, avoiding shifting all the elements in between. This trades a possibly different relative order for fewer total writes when matches are infrequent.

### Dry run for nums = [0, 1, 2, 2, 3], val = 2

| Step | Result | Why |
|---|---|---|
| Index 0 (0), not a match, move on | range still [0, 5) | 0 is not val, so it already belongs in the surviving prefix and simply gets passed over |
| Index 1 (1), not a match, move on | range still [0, 5) | 1 is also not val, so it stays exactly where it is |
| Index 2 (2), a match, swap with the last element (3) and shrink the range | [0, 1, 3, 2, 2], range now [0, 4) | Rather than shifting every element after index 2 forward, the single matching value is replaced in one swap by whatever currently sits at the range's last position |
| Index 2 is now 3, not a match, move on | range still [0, 4) | The newly swapped-in value at index 2 must be checked before advancing, since it was never examined before arriving here |
| Index 3 (2), a match, swap with the new last element (3) and shrink | [0, 1, 3, 3, 2], range now [0, 3) | The considered range has shrunk to exclude the previously swapped element, and this new match is resolved the same way |
| Loop ends, new length is 3 | final array (first 3 elements): [0, 1, 3] | The considered range has shrunk down to exactly the count of surviving elements |

![](../images/remove-element/1784729344872-316984084.png)

*Further optimization: swap a matching element with the last element instead of shifting everything*

**python**

```python
def remove_element(nums, val):
    n = len(nums)
    i = 0
    while i < n:
        if nums[i] == val:
            nums[i] = nums[n - 1]                                 # swap in the last element instead of shifting
            n -= 1                                                    # shrink the considered range by one
        else:
            i += 1
    return n


if __name__ == "__main__":
    nums = [0, 1, 2, 2, 3]
    k = remove_element(nums, 2)
    print(k, nums[:k])
```

**java**

```java
import java.util.*;

public class Main {
    int removeElement(int[] nums, int val) {
        int n = nums.length;
        int i = 0;
        while (i < n) {
            if (nums[i] == val) {
                nums[i] = nums[n - 1];                                     // swap in the last element instead of shifting
                n--;                                                          // shrink the considered range by one
            } else {
                i++;
            }
        }
        return n;
    }

    public static void main(String[] args) {
        int[] nums = {0, 1, 2, 2, 3};
        Main solution = new Main();
        int k = solution.removeElement(nums, 2);
        System.out.println(k + " " + Arrays.toString(Arrays.copyOfRange(nums, 0, k)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int removeElement(vector<int>& nums, int val) {
    int n = (int)nums.size();
    int i = 0;
    while (i < n) {
        if (nums[i] == val) {
            nums[i] = nums[n - 1];                                       // swap in the last element instead of shifting
            n--;                                                            // shrink the considered range by one
        } else {
            i++;
        }
    }
    return n;
}

int main() {
    vector<int> nums = {0, 1, 2, 2, 3};
    int k = removeElement(nums, 2);
    cout << k << " ";
    for (int i = 0; i < k; i++) cout << nums[i] << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n) worst case, but performs fewer total writes than the write pointer approach when matches of val are rare.  
> **Space:** O(1) extra.

### Code walkthrough

- n starts as the full array length but shrinks every time a match is found, since the range from 0 to n always represents "elements not yet confirmed as survivors or removed".
- The read index i only advances when the current element is confirmed to survive, not equal to val, since a value just swapped in from the end has not yet been checked and must be examined at the same index next.
- Overwriting the matching element directly with whatever is currently the last element of the shrinking range happens in a single write, instead of shifting every element in between.
- The loop naturally terminates once the read index catches up to the shrinking boundary, at which point every element from 0 up to that boundary has been confirmed a survivor.

---

## 11. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (separate survivors array) | O(n) | O(n) | Correct, but allocates and then copies back an entirely separate array |
| Optimized (write pointer) | O(n) | O(1) extra | A single pass, compacting survivors directly into the front of nums |
| Further optimized (swap with the end) | O(n) worst case | O(1) extra | Same asymptotic bound, but fewer total writes when matches of val are rare, since each match costs one swap regardless of position |

---

## 12. Key Takeaways

Both optimized approaches are the standard "in place partition" pattern, and choosing between them depends on whether matches are expected to be common, favoring the simple write pointer, or rare, favoring the swap with the end technique, which minimizes total writes.

### Common mistakes

- Forgetting that the problem only cares about the first "new length" elements being correct, not the elements past that point, which is what makes the swap-with-end technique valid despite reordering elements.
- Advancing the read pointer even when a swap just brought in a brand new, unchecked value at the current index in the swap-based approach, which would skip checking it entirely and could leave an undetected match in the final result.
- Using the write-pointer approach's read index to also drive the swap-based approach's loop increment, conflating two structurally different techniques that advance their pointers under different conditions.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| val never appearing in nums | Both approaches correctly leave the array untouched and return the original length, since no element ever triggers a skip or swap |
| Every element equal to val | The resulting length correctly becomes 0, since every single element is removed |

### Interview tips

- Mention both variants and the trade off between them explicitly, since recognizing that order does not need to be preserved is what unlocks the swap-with-end optimization as a legitimate alternative.

> **If The Interviewer Says This, Think This**
> 
> "Remove elements in place, order of survivors does not matter" points toward a trailing write pointer first for simplicity, then the swap-with-end alternative as a refinement when matches are expected to be rare.

### Interview Follow-up Questions

- How would this change if the order of survivors did need to be preserved? The swap-with-end technique would no longer be valid, since it can reorder elements; only the write-pointer approach, which preserves relative order among survivors, would remain applicable.
- What if val could be a whole range of values instead of a single one? Both techniques generalize directly, just replacing the equality check with a range-membership check.
- How would you extend this to removing duplicates instead of a specific value, like Remove Duplicates from Sorted Array? A similar write-pointer technique applies, but the "keep" condition becomes "differs from the previously kept element" instead of "differs from a fixed val", which additionally relies on the array being sorted.

### Pattern Connections

- Classic "in-place partition" pattern, the same core idea behind the partition step of quicksort, separating elements into "keep" and "discard" groups without extra space.
- Same "write pointer trails a read pointer" technique as Move Zeroes and Remove Duplicates from Sorted Array, all compacting survivors toward the front of the same array.
- Same "trade order for fewer writes" tradeoff seen whenever a problem's constraints are relaxed just enough to allow a swap-based shortcut instead of a full shift.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (write pointer): O(n) time, O(1) space.  
> Further optimized (swap with the end): O(n) time worst case, O(1) space, fewer writes when matches are rare.

---

## 13. Final Summary

- **Pattern:** In-place partition via a write pointer, or a swap-with-the-end refinement when matches are rare
- **Core Idea:** Since survivors' relative order does not need to be preserved, elements can be compacted directly within the original array, either by trailing write pointer or by swapping matches with the shrinking range's last element
- **Time:** O(n) for both optimized approaches
- **Space:** O(1) extra for both
- **Most Important Observation:** Relaxing an order-preservation constraint unlocks cheaper in-place techniques, from a simple write pointer to an even sparser swap-with-end approach
- **Interview Difficulty:** Easy to Medium
- **One-line memory trick:** Order does not matter, so compact in place: write pointer for simplicity, swap-with-end for fewer writes

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer val, remove all occurrences of val in nums in-place. Then return the number of elements in nums which are not equal to val.

Consider the number of elements in nums which are not equal to val to be k. To get accepted, you need to do the following things:
- Change the array nums such that the first k elements of nums contain the elements which are not equal to val.
- The remaining elements of nums after position k are not important, and neither is the size of nums.
- Return k.

On LeetCode the first k elements may be in any order. Here they are printed and compared exactly, so the k kept elements must stay in their original relative order. The usual two pointer copy (walk through nums and copy every element that is not val to the next free position) gives exactly this order.

If nums is empty or every element equals val, k is 0.

Input format: the first line contains two integers n and val, where n is the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: print k on the first line. On the second line print the k remaining elements in their original order, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [3,2,2,3], val = 3
Output: 2
2 2
```

Both 3's are removed. The two 2's remain, so k = 2 and the first two elements are 2 and 2.
**Example 2**

```
Input:  nums = [0,1,2,2,3,0,4,2], val = 2
Output: 5
0 1 3 0 4
```

The three 2's are removed. The other five elements keep their order: 0, 1, 3, 0, 4, so k = 5.

## Constraints

- `0 <= nums.length <= 100`
- `0 <= nums[i] <= 50`
- `0 <= val <= 100`

## Hints

<details><summary>Hint 1</summary>

Building a brand new array of only the non-matching elements works, but this can also be done in-place, without allocating extra space.

</details>

<details><summary>Hint 2</summary>

Use a 'write pointer' that only advances when a non-matching value is placed there, letting every kept value get compacted toward the front.

</details>

<details><summary>Hint 3</summary>

Scan through nums once with a separate 'read pointer'; whenever the current value does not equal val, copy it to the write pointer's position and advance the write pointer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, val;
    cin >> n >> val;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print k (the count of elements remaining after removing every
    // occurrence of val) on the first line, then those k remaining
    // elements, in their original relative order, space-separated on the
    // second line.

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
        int val = sc.nextInt();
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print k (the count of elements remaining after removing every
        // occurrence of val) on the first line, then those k remaining
        // elements, in their original relative order, space-separated on the
        // second line.
    }
}

```

**python**

```python
def main():
    n, val = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print k (the count of elements remaining after removing every
    # occurrence of val) on the first line, then those k remaining
    # elements, in their original relative order, space-separated on the
    # second line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, val] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print k (the count of elements remaining after removing every
// occurrence of val) on the first line, then those k remaining
// elements, in their original relative order, space-separated on the
// second line.

```

## Sample test cases

**Test 1**

Input:

```
4 3
3 2 2 3
```

Expected output:

```
2
2 2
```
**Test 2**

Input:

```
8 2
0 1 2 2 3 0 4 2
```

Expected output:

```
5
0 1 3 0 4
```

