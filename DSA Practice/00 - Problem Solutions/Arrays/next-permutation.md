# Next Permutation

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: arrays · Category: Arrays

> Brute force to optimized: generating every permutation versus the pivot, swap, and reverse technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/next-permutation  
Code editor: https://algorithmxlr8.io/solve-dsa/next-permutation

## 1. Problem Statement

**Problem Summary:** Given an array of numbers nums representing a permutation, rearrange it in place into the lexicographically next greater permutation. If no such greater arrangement exists (the array is already the highest possible permutation), rearrange it into the lowest possible order instead.

![](../images/next-permutation/1784799653027-343413241.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Rearrange nums in place into the next greater permutation, or the lowest one if none exists. |
| Input | nums, an array of n integers, possibly with repeated values. |
| Output | The same array, modified in place, no return value needed. |
| Constraints | 1 <= nums.length <= 100, values can repeat. |
| Requirements | The rearrangement must be done in place using only constant extra space. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Find the pivot just before the longest descending suffix, swap it with the smallest larger tail value, then reverse the tail. |
| Difficulty | Intermediate |
| Tags | Arrays |
| Interview Focus | Recognizing that a descending suffix is already at its own maximum, so the smallest possible increase must come from changing the single element just before it. |

---

## 3. Understand the Problem

Given an array of numbers **nums** representing a permutation, rearrange it in place into the lexicographically next greater permutation. If no such greater arrangement exists (the array is already the highest possible permutation), rearrange it into the lowest possible order instead.

> **Analogy: The Next Entry in a Dictionary of Number Orderings**
> 
> Like flipping to the very next page in a dictionary that lists every possible ordering of a fixed set of numbers, alphabetically. If the current ordering is already the very last page, the next page wraps back around to the very first one.

![](../images/next-permutation/1784664665606-475426393.png)

*Rearrange into the next greater ordering, or wrap to the smallest if none exists*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3]

| Step | Result | Why |
|---|---|---|
| The next ordering after 1, 2, 3 among all orderings of these values | 1, 3, 2 | swapping the last two values gives the smallest arrangement that is still strictly greater |
| Answer | [1, 3, 2] | no ordering between 1,2,3 and 1,3,2 exists among permutations of these values |

### Example: nums = [3, 2, 1]

| Step | Result | Why |
|---|---|---|
| This is already the highest possible ordering of these values | wrap around to the lowest ordering | no permutation of these values is greater than a fully descending one |
| Answer | [1, 2, 3] | the lowest ordering is simply every value sorted ascending |

### Edge case: nums = [1, 1, 5]

With a repeated value, the next ordering after 1, 1, 5 is **[1, 5, 1]**, the smallest possible rearrangement that is still strictly greater than the current one.

---

## 5. How Should We Think?

It helps to ask what "the very next" arrangement structurally requires: the smallest possible increase, changing as little of the array as possible.

> 💡 **How Should We Think?**
> 
> Observation 1: Rotate Array already showed that reversing a segment in place, using a simple two pointer swap, is a cheap way to rearrange values without any extra storage.  
>   
> Observation 2: A suffix that is already arranged in strictly descending order is already at its own largest possible arrangement, so no amount of rearranging within that suffix alone can ever make it bigger.  
>   
> Observation 3: The only way to get something strictly larger is to change the single element sitting just before that descending suffix, the pivot, by swapping it with the smallest suffix value that is still larger than it, guaranteeing the smallest possible increase.  
>   
> Observation 4: Since the suffix was strictly descending before that swap, it is still descending afterward, so reversing it turns it into ascending order, its own smallest possible arrangement, confirmed by tracing nums equal to [1, 2, 3] through to the correct next permutation, [1, 3, 2].

Recognizing that a descending suffix is already maximal, and that the smallest possible increase must come from the pivot just before it, is what turns this into a three step in place rearrangement instead of a full enumeration.

---

## 6. Brute Force Solution

Generate every possible permutation of the array, sort them all in increasing order, locate the current arrangement in that sorted list, and return whichever permutation comes right after it, wrapping to the first one if the current arrangement is already the last.

### Step by step algorithm

- Generate every distinct permutation of the array.
- Sort all of those permutations lexicographically.
- Find the index of the current arrangement within that sorted list.
- Return the very next permutation in the list, or the first one if the current arrangement was already the last.

**python**

```python
from itertools import permutations

def next_permutation_bruteforce(nums):
    all_perms = sorted(set(permutations(nums)))              # every distinct ordering, sorted
    current = tuple(nums)
    index = all_perms.index(current)
    next_perm = all_perms[(index + 1) % len(all_perms)]         # wrap around if already the last one
    for i in range(len(nums)):
        nums[i] = next_perm[i]


if __name__ == "__main__":
    nums = [1, 2, 3]
    next_permutation_bruteforce(nums)
    print(nums)
```

**java**

```java
import java.util.*;

public class Main {
    void generateAllPermutations(int[] nums, int start, List<List<Integer>> result) {
        if (start == nums.length) {
            List<Integer> perm = new ArrayList<>();
            for (int num : nums) perm.add(num);
            result.add(perm);
            return;
        }
        for (int i = start; i < nums.length; i++) {
            int temp = nums[start]; nums[start] = nums[i]; nums[i] = temp;
            generateAllPermutations(nums, start + 1, result);
            temp = nums[start]; nums[start] = nums[i]; nums[i] = temp;
        }
    }

    void nextPermutationBruteForce(int[] nums) {
        List<Integer> current = new ArrayList<>();
        for (int num : nums) current.add(num);
        List<List<Integer>> allPerms = new ArrayList<>();
        generateAllPermutations(nums, 0, allPerms);                  // generate every distinct ordering
        Set<List<Integer>> distinct = new TreeSet<>((a, b) -> {
            for (int i = 0; i < a.size(); i++) {
                if (!a.get(i).equals(b.get(i))) return a.get(i) - b.get(i);
            }
            return 0;
        });
        distinct.addAll(allPerms);
        List<List<Integer>> sortedPerms = new ArrayList<>(distinct);   // sort them all lexicographically
        int index = sortedPerms.indexOf(current);
        List<Integer> nextPerm = sortedPerms.get((index + 1) % sortedPerms.size());  // wrap around if already the last
        for (int i = 0; i < nums.length; i++) nums[i] = nextPerm.get(i);
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3};
        Main solution = new Main();
        solution.nextPermutationBruteForce(nums);
        System.out.println(Arrays.toString(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void nextPermutationBruteForce(vector<int>& nums) {
    vector<int> current = nums;
    vector<vector<int>> allPerms;
    vector<int> working = nums;
    sort(working.begin(), working.end());
    do {
        allPerms.push_back(working);                                 // collect every distinct ordering
    } while (next_permutation(working.begin(), working.end()));
    int index = (int)(find(allPerms.begin(), allPerms.end(), current) - allPerms.begin());
    nums = allPerms[(index + 1) % allPerms.size()];                    // wrap around if already the last
}

int main() {
    vector<int> nums = {1, 2, 3};
    nextPermutationBruteForce(nums);
    for (int val : nums) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Every distinct permutation is generated explicitly, so the search space directly mirrors the problem's own definition of "the next arrangement".
- Sorting the permutations lexicographically is what makes locating "the very next one" a simple index lookup.
- Wrapping around to the first permutation when the current one is already last directly matches the problem's stated fallback behavior.

---

## 7. Analyze the Brute Force

Since every possible ordering is enumerated and sorted, the arrangement immediately after the current one is guaranteed to be found correctly.

> **Time and Space Complexity**
> 
> **Time:** O(n factorial times n log n), for generating and sorting every permutation.  
> **Space:** O(n factorial), to store every permutation.

**Limitation:** this is completely impractical beyond very small arrays, since the number of permutations grows factorially, when the actual next permutation can be found by changing only a small suffix of the array.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it materializes every one of the n factorial possible orderings just to find the single one that comes immediately after the current arrangement.  
>   
> What recognizing a maximal descending suffix fixes directly: any suffix already arranged in strictly descending order cannot be rearranged within itself to become any larger, so the search for a bigger arrangement must look further left.  
>   
> What has to change to get bigger: the element just before that descending suffix, the pivot, swapped with the smallest suffix value still greater than it, produces the smallest possible increase.  
>   
> The core idea: locate the pivot, swap it with the smallest larger value in the descending suffix, then reverse that suffix (still descending after the swap) into ascending order, its own smallest possible arrangement.

The next permutation only ever needs to change the smallest possible suffix of the array. Scan from the right to find the longest suffix that is already non increasing (a "descending tail"), since no rearrangement of a purely descending tail alone can ever make it larger. The element immediately before that tail, called the pivot, is the one that must be swapped with the smallest value in the tail that is still larger than it. Then, since the tail was descending before the swap, reversing it turns it into the smallest possible non decreasing order, giving the smallest arrangement that is still strictly greater than the original.

---

## 9. Optimized Solution

Find the pivot just before the longest descending suffix, swap it with the smallest larger value in that suffix, then reverse the suffix.

### Dry run for nums = [1, 2, 3]

| Step | Result |
|---|---|
| Scan from the right for the descending suffix | only [3] is descending, so index 1 (value 2) is the pivot |
| Find the smallest value in the suffix greater than the pivot (2) | that value is 3 |
| Swap the pivot with that value | [1, 3, 2] |
| Reverse everything after the pivot's position | suffix [2] is already length 1, nothing changes |
| Final answer | [1, 3, 2] |

### Dry run for nums = [3, 2, 1]

| Step | Result |
|---|---|
| Scan from the right for the descending suffix | the entire array [3, 2, 1] is descending |
| No pivot exists before the suffix | this is already the highest permutation |
| Reverse the entire array instead | [1, 2, 3] |

![](../images/next-permutation/1784664667335-435896182.png)

*Optimized: find the pivot before the descending suffix, swap, then reverse the suffix*

**python**

```python
def next_permutation(nums):
    n = len(nums)
    i = n - 2
    while i >= 0 and nums[i] >= nums[i + 1]:                  # find the end of the descending suffix
        i -= 1
    if i >= 0:
        j = n - 1
        while nums[j] <= nums[i]:                               # find the smallest suffix value greater than pivot
            j -= 1
        nums[i], nums[j] = nums[j], nums[i]                       # swap the pivot with that value
    left, right = i + 1, n - 1
    while left < right:
        nums[left], nums[right] = nums[right], nums[left]          # reverse the suffix into ascending order
        left += 1
        right -= 1


if __name__ == "__main__":
    nums = [1, 2, 3]
    next_permutation(nums)
    print(nums)
```

**java**

```java
public class Main {
    void nextPermutation(int[] nums) {
        int n = nums.length;
        int i = n - 2;
        while (i >= 0 && nums[i] >= nums[i + 1]) i--;               // find the end of the descending suffix
        if (i >= 0) {
            int j = n - 1;
            while (nums[j] <= nums[i]) j--;                            // find the smallest suffix value greater than pivot
            int temp = nums[i];
            nums[i] = nums[j];
            nums[j] = temp;                                             // swap the pivot with that value
        }
        int left = i + 1, right = n - 1;
        while (left < right) {
            int temp = nums[left];
            nums[left] = nums[right];
            nums[right] = temp;                                          // reverse the suffix into ascending order
            left++;
            right--;
        }
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3};
        Main solution = new Main();
        solution.nextPermutation(nums);
        System.out.println(java.util.Arrays.toString(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void nextPermutation(vector<int>& nums) {
    int n = (int)nums.size();
    int i = n - 2;
    while (i >= 0 && nums[i] >= nums[i + 1]) i--;                 // find the end of the descending suffix
    if (i >= 0) {
        int j = n - 1;
        while (nums[j] <= nums[i]) j--;                              // find the smallest suffix value greater than pivot
        swap(nums[i], nums[j]);                                        // swap the pivot with that value
    }
    reverse(nums.begin() + i + 1, nums.end());                        // reverse the suffix into ascending order
}

int main() {
    vector<int> nums = {1, 2, 3};
    nextPermutation(nums);
    for (int val : nums) cout << val << " ";
    cout << endl;
    return 0;
}
```

### Why This Works

This works because the descending suffix found by the first scan is already at its own largest possible internal arrangement, so the only way to produce something strictly greater is to increase the pivot just before it to the smallest value in the suffix still larger than it, and then arrange the remaining suffix values in their own smallest possible order, which reversing the (still descending) suffix achieves directly.

| Case | What Happens | Result |
|---|---|---|
| A valid pivot exists before the descending suffix | It is swapped with the smallest suffix value still greater than it, then the suffix is reversed | The smallest arrangement strictly greater than the original is produced |
| No pivot exists, the entire array is descending | The swap step is skipped and the whole array is reversed | The array wraps around correctly to its lowest possible ordering |

> **Time and Space Complexity**
> 
> **Time:** O(n), each of the three scans (find the suffix, find the swap target, reverse) touches each element a constant number of times.  
> **Space:** O(1), everything is rearranged in place.

---

## 10. Complexity Comparison

| Solution | Time | Space | Scales to Large n | Interview Recommendation |
|---|---|---|---|---|
| Brute force (enumerate every permutation) | O(n factorial times n log n) | O(n factorial) | No, becomes infeasible almost immediately | Only useful to illustrate the definition, never a real answer. |
| Optimized (pivot, swap, reverse) | O(n) | O(1) | Yes | The expected answer, the standard next permutation algorithm. |

---

## 11. Key Takeaways

The three step pattern used here (find the descending suffix, swap the pivot with the smallest larger tail value, reverse the tail) is the standard algorithm for next permutation problems in general, not specific to any one input.

### Common Mistakes

- Searching for the largest tail value to swap with the pivot instead of the smallest one that is still larger than it, which produces a valid but not the smallest possible next arrangement.
- Forgetting the special case where no pivot exists at all (the whole array is descending), which requires simply reversing the entire array instead of skipping the swap and reversing an empty suffix.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An array already in its highest possible order | Must wrap around to the lowest order. |
| Arrays containing duplicate values | The "smallest tail value strictly greater than the pivot" rule already handles this correctly without any special casing. |

### Interview Tips

Walk through why the tail found in the first step must be non increasing: if any earlier position within it could be increased, that would already have produced a smaller "next" arrangement than the one being sought, contradicting how far right the descending suffix extends.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this in place without extra space"**, think: find the pivot before the descending suffix, swap with the smallest larger tail value, reverse the tail.  
> If the interviewer says **"what if the array is already the largest permutation"**, think: no pivot exists, so reverse the entire array back to its smallest ordering.  
> If the interviewer says **"what about duplicate values"**, think: the same swap rule, smallest tail value strictly greater than the pivot, already handles duplicates correctly.

### Interview Follow-up Questions

- Why must the suffix found in the first scan always be non increasing?
- Why does swapping with the smallest larger tail value, rather than any larger value, guarantee the smallest possible next arrangement?
- How would you adapt this algorithm to find the previous permutation instead of the next one?
- How would you find the k-th next permutation efficiently without repeating this process k times?
- How would duplicate values change the total count of distinct permutations, and does that affect this algorithm at all?

### Pattern Connections

- Rotate Array, whose in place two pointer reversal is the exact building block reused here to flip the descending suffix into ascending order.
- Max Chunks to Make Sorted II and Trapping Rain Water, which also scan for a specific structural boundary (a violation point or a wall) before acting, the same "scan for structure first, then act" instinct applied here to a descending suffix.
- Any problem asking for the lexicographically next or previous arrangement of a sequence, where the pivot, swap, and reverse technique is the standard, general purpose algorithm.

> **Complexity Summary**
> 
> Brute force: about O(n factorial times n log n) time, O(n factorial) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** find the pivot just before the longest descending suffix, swap it with the smallest larger tail value, then reverse the tail.
- **Core Idea:** a descending suffix is already at its own maximum, so the smallest possible increase comes from swapping the pivot just before it with the smallest larger tail value, then reversing that tail into its own smallest order.
- **Time:** O(n factorial times n log n) for the brute force, O(n) for the optimized approach.
- **Space:** O(n factorial) for the brute force, O(1) for the optimized approach.
- **Most Important Observation:** a purely descending suffix cannot be rearranged within itself to become larger, so any increase must come from the element just before it.
- **Interview Difficulty:** the three step algorithm is well known; correctly proving why each step is necessary, and handling the no-pivot wraparound case, is what shows real understanding.
- **One line memory trick:** find the pivot before the descending tail, swap with the smallest bigger tail value, then reverse the tail.

---

# Practice in the code editor

## Problem

A permutation of an array of integers is an arrangement of its members into a sequence or linear order.

- For example, for arr = [1,2,3], the following are all the permutations of arr: [1,2,3], [1,3,2], [2,1,3], [2,3,1], [3,1,2], [3,2,1].

The next permutation of an array of integers is the next lexicographically greater permutation of its integer. More formally, if all the permutations of the array are sorted in one container according to their lexicographical order, then the next permutation of that array is the permutation that follows it in the sorted container. If such arrangement is not possible, the array must be rearranged as the lowest possible order (i.e., sorted in ascending order).

- For example, the next permutation of arr = [1,2,3] is [1,3,2].
- Similarly, the next permutation of arr = [2,3,1] is [3,1,2].
- While the next permutation of arr = [3,2,1] is [1,2,3] because [3,2,1] does not have a lexicographical larger rearrangement.

Given an array of integers nums, find the next permutation of nums.

The replacement must be in place and use only constant extra memory.

The array may contain duplicate values. Arrangements that look the same count only once, so the next permutation is the smallest arrangement that is strictly greater than the current one.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print the n elements of nums after rearranging them into the next permutation, space-separated on a single line.

## Examples

**Example 1**

```
Input:  nums = [1,2,3]
Output: [1,3,2]
```

The permutations of [1,2,3] in lexicographic order are [1,2,3], [1,3,2], [2,1,3], ... so the one right after [1,2,3] is [1,3,2].
**Example 2**

```
Input:  nums = [3,2,1]
Output: [1,2,3]
```

[3,2,1] is the largest arrangement, so there is no greater permutation and the array is rearranged into ascending order.
**Example 3**

```
Input:  nums = [1,1,5]
Output: [1,5,1]
```

The distinct arrangements in order are [1,1,5], [1,5,1], [5,1,1], so the next one after [1,1,5] is [1,5,1].

## Constraints

- `1 <= nums.length <= 100`
- `0 <= nums[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Scanning from the right, find the first position where the sequence stops being non-increasing; everything to the right of that position is already the largest possible arrangement for those values.

</details>

<details><summary>Hint 2</summary>

Once found, that position's value needs to be swapped with the smallest value to its right that is still larger than it, which guarantees the smallest possible increase.

</details>

<details><summary>Hint 3</summary>

After that swap, reverse everything to the right of that position, since it was in descending order (the largest arrangement) and needs to become ascending (the smallest arrangement) to produce the very next permutation overall.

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
    // Print the lexicographically next greater permutation of nums, or the
    // lowest possible order if none exists, space-separated.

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
        // Print the lexicographically next greater permutation of nums, or the
        // lowest possible order if none exists, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the lexicographically next greater permutation of nums, or the
    # lowest possible order if none exists, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the lexicographically next greater permutation of nums, or the
// lowest possible order if none exists, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 3
```

Expected output:

```
1 3 2
```
**Test 2**

Input:

```
3
3 2 1
```

Expected output:

```
1 2 3
```
**Test 3**

Input:

```
3
1 1 5
```

Expected output:

```
1 5 1
```

