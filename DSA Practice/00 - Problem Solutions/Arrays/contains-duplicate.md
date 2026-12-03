# Contains Duplicate

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: arrays, hash-table, sorting · Category: Arrays

> Brute force to optimized: pairwise comparison versus a hash set versus sorting for constant extra space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/contains-duplicate  
Code editor: https://algorithmxlr8.io/solve-dsa/contains-duplicate

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums, return true if any value appears at least twice in the array, and return false if every element is distinct.

![](../images/contains-duplicate/1784796861451-562719503.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given nums, determine whether any value repeats anywhere in the array. |
| Input | nums, an array of integers. |
| Output | A boolean, true if any value appears more than once, false if every value is distinct. |
| Constraints | 1 <= nums.length <= 100000, values may be positive, negative, or zero. |
| Requirements | This is a read-only membership check with a single boolean output; there is no requirement to identify which value repeats or where. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Hash set membership checking, the simplest possible form of "have I seen this before", plus a classic time-versus-space trade off against sorting. |
| Difficulty | Beginner |
| Tags | Arrays, Hash Table, Sorting |
| Interview Focus | Recognizing this needs only a hash set, not a hash map, since no position or complement needs to be remembered, only membership; and knowing when sorting is a better trade off than hashing. |

---

## 3. Understand the Problem

Given an array of integers **nums**, return true if any value appears at least twice in the array, and return false if every element is distinct.

> **Analogy: Checking a Guest List for Repeats**
> 
> Like scanning a sign in sheet at an event to see whether any name was written down twice. The moment a name that has already been seen shows up again, the answer is immediately yes.

![](../images/contains-duplicate/1784663517676-487431312.png)

*A repeated value anywhere in the array makes the answer true*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 1]

| Step | Result |
|---|---|
| The value 1 appears at index 0 and again at index 3 | a duplicate exists |
| Answer | true |

### Example: nums = [1, 2, 3, 4]

| Step | Result |
|---|---|
| Every value from 1 to 4 appears exactly once | no duplicate exists |
| Answer | false |

### Edge case: nums = [1]

With only a single element, there is nothing for it to repeat with, so the answer is always **false**.

---

## 5. How Should We Think?

This problem is worth comparing directly against Two Sum, to see exactly how much simpler "have I seen this before" becomes once there is no complement to compute.

> 💡 **How Should We Think?**
> 
> Observation 1: This is the same "have I seen this before" family already used for Two Sum, except here the question is even simpler, has this exact value appeared before, with no complement to compute at all.  
>   
> Observation 2: Since only membership matters here, not a stored index or position, a hash set is the right structure, simpler than Two Sum's hash map, which needed to remember where each value was seen.  
>   
> Observation 3: Testing nums equal to [1, 2, 3, 1] confirms it, the value 1 is recognized as a duplicate the instant it is seen a second time, with no need to compare it against every other individual element.  
>   
> Observation 4: If memory is constrained but the array is allowed to be reordered, there is a second valid trade off entirely, sorting first brings every duplicate pair physically next to each other, trading the hash set's extra memory for a slower but more memory-frugal approach.

Recognizing this as a simpler cousin of Two Sum, needing only a set instead of a map, is what makes the hash based solution immediate rather than something to re-derive.

---

## 6. Brute Force Solution

Compare every pair of elements directly, and if any two match, a duplicate has been found.

### Step by step algorithm

- For every index i from 0 to n minus 1, look at every index j after i.
- If nums[i] equals nums[j], a duplicate exists, return true immediately.
- If no pair ever matches, return false.

**python**

```python
def contains_duplicate(nums):
    n = len(nums)
    for i in range(n):                                     # try every index as the first value
        for j in range(i + 1, n):                            # try every later index as the second value
            if nums[i] == nums[j]:
                return True                                       # a matching pair was found
    return False


if __name__ == "__main__":
    nums = [1, 2, 3, 1]
    print(contains_duplicate(nums))
```

**java**

```java
import java.util.*;

public class Main {
    boolean containsDuplicate(int[] nums) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {                             // try every index as the first value
            for (int j = i + 1; j < n; j++) {                       // try every later index as the second value
                if (nums[i] == nums[j]) {
                    return true;                                        // a matching pair was found
                }
            }
        }
        return false;
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 1};
        Main solution = new Main();
        System.out.println(solution.containsDuplicate(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool containsDuplicate(vector<int>& nums) {
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {                              // try every index as the first value
        for (int j = i + 1; j < n; j++) {                        // try every later index as the second value
            if (nums[i] == nums[j]) {
                return true;                                         // a matching pair was found
            }
        }
    }
    return false;
}

int main() {
    vector<int> nums = {1, 2, 3, 1};
    cout << boolalpha << containsDuplicate(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop starts at i plus 1, so every pair is compared exactly once, with no element ever compared against itself.
- The function returns true the instant any match is found, avoiding unnecessary comparisons once a duplicate is already confirmed.
- Only a direct equality check is performed per pair, with no supporting data structure, since the brute force intentionally trades memory for simplicity.

---

## 7. Analyze the Brute Force

This checks every possible pair, so any duplicate that exists is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), for the nested comparison of every pair.  
> **Space:** O(1), no extra data structure is used.

**Limitation:** re-comparing already examined values against every later value wastes almost all of the work. Once a value has been seen, checking whether it shows up again should not require rescanning the rest of the array from scratch.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every pair works but is wasteful: a value gets compared against every later value individually, even though all that ever matters is whether it has shown up anywhere before.  
>   
> What stays the same as Two Sum: the underlying idea, remember what has already been encountered and check a hash structure directly instead of scanning.  
>   
> What is simpler here than Two Sum: only membership needs to be tracked, has this value been seen, not a stored index or a computed complement, so a hash set is enough, a hash map is not needed.  
>   
> Can a hash set answer "has this been seen" in constant time: yes, a single lookup replaces comparing against every later element individually.  
>   
> The core idea: walk the array once, checking each value against a hash set before adding it, returning true the moment a value is already present.

Keep a set of every value seen so far while walking through the array once. For each new value, check whether it is already in the set. If it is, a duplicate has been found. Otherwise add it to the set and continue. Constant time average set lookups and insertions turn the pairwise comparison into a single linear pass.

---

## 9. Optimized Solution

Walk through the array once, checking each value against a hash set before adding it.

### Dry run for nums = [1, 2, 3, 1]

| Value | Already in set | Action |
|---|---|---|
| 1 | no | add 1 to the set |
| 2 | no | add 2 to the set |
| 3 | no | add 3 to the set |
| 1 | yes | return true |

![](../images/contains-duplicate/1784663519408-988745681.png)

*Optimized: one pass, checking a hash set before inserting each value*

**python**

```python
def contains_duplicate(nums):
    seen = set()                                            # holds every distinct value visited so far
    for num in nums:
        if num in seen:
            return True                                          # this value has already appeared once
        seen.add(num)
    return False


if __name__ == "__main__":
    nums = [1, 2, 3, 1]
    print(contains_duplicate(nums))
```

**java**

```java
import java.util.*;

public class Main {
    boolean containsDuplicate(int[] nums) {
        Set<Integer> seen = new HashSet<>();                      // holds every distinct value visited so far
        for (int num : nums) {
            if (seen.contains(num)) {
                return true;                                            // this value has already appeared once
            }
            seen.add(num);
        }
        return false;
    }

    public static void main(String[] args) {
        int[] nums = {1, 2, 3, 1};
        Main solution = new Main();
        System.out.println(solution.containsDuplicate(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool containsDuplicate(vector<int>& nums) {
    unordered_set<int> seen;                                   // holds every distinct value visited so far
    for (int num : nums) {
        if (seen.count(num)) {
            return true;                                             // this value has already appeared once
        }
        seen.insert(num);
    }
    return false;
}

int main() {
    vector<int> nums = {1, 2, 3, 1};
    cout << boolalpha << containsDuplicate(nums) << endl;
    return 0;
}
```

### Why This Works

This works because checking the set happens before the current value is inserted, so a value is only ever reported as a duplicate once it has genuinely already appeared earlier in the array; since the set membership check and insertion both run in constant time on average, one full pass is sufficient to detect any duplicate that exists anywhere in the array.

| Case | What Happens | Result |
|---|---|---|
| The current value is not yet in the set | It is inserted so future occurrences of it can be recognized | The scan continues, no duplicate found yet |
| The current value is already in the set | The function returns true immediately | No further elements need to be examined once a genuine duplicate is confirmed |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant time average set operations.  
> **Space:** O(n), for the set, which in the worst case (no duplicates at all) stores every element.

---

## 10. Further Optimization: Sorting to Trade Time for Space

The hash set uses O(n) extra memory. If memory is constrained but the array is allowed to be rearranged, sorting the array first brings every duplicate pair next to each other, so a single pass comparing each element to its neighbor is enough, using only O(1) extra space beyond the sort itself.

### Dry run for nums = [4, 1, 2, 1]

| Step | Array state | Result |
|---|---|---|
| Sort the array | [1, 1, 2, 4] | duplicates are now adjacent |
| Compare index 0 and 1 | 1 equals 1 | duplicate found, return true |

![](../images/contains-duplicate/1784663521271-507911922.png)

*Further optimization: sort first, then only neighboring elements need to be compared*

**python**

```python
def contains_duplicate(nums):
    nums.sort()                                             # bring equal values next to each other
    for i in range(1, len(nums)):
        if nums[i] == nums[i - 1]:
            return True                                          # two neighbors are equal
    return False


if __name__ == "__main__":
    nums = [4, 1, 2, 1]
    print(contains_duplicate(nums))
```

**java**

```java
import java.util.*;

public class Main {
    boolean containsDuplicate(int[] nums) {
        Arrays.sort(nums);                                        // bring equal values next to each other
        for (int i = 1; i < nums.length; i++) {
            if (nums[i] == nums[i - 1]) {
                return true;                                            // two neighbors are equal
            }
        }
        return false;
    }

    public static void main(String[] args) {
        int[] nums = {4, 1, 2, 1};
        Main solution = new Main();
        System.out.println(solution.containsDuplicate(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool containsDuplicate(vector<int>& nums) {
    sort(nums.begin(), nums.end());                            // bring equal values next to each other
    for (int i = 1; i < (int)nums.size(); i++) {
        if (nums[i] == nums[i - 1]) {
            return true;                                             // two neighbors are equal
        }
    }
    return false;
}

int main() {
    vector<int> nums = {4, 1, 2, 1};
    cout << boolalpha << containsDuplicate(nums) << endl;
    return 0;
}
```

### Code walkthrough

- Sorting the array first guarantees that if any two equal values exist anywhere in the array, they end up directly adjacent to each other.
- A single forward pass comparing each element only to the one immediately before it is then enough to catch any duplicate, since no duplicate pair could ever be separated by a different value after sorting.
- This trades the hash set's O(n) memory for the sort's O(1) extra space, at the cost of both a slower O(n log n) running time and permanently losing the array's original order.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(1) extra space beyond the sort itself (or whatever the sorting algorithm implementation requires), a real improvement over the O(n) hash set when the array may be reordered.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every pair) | O(n squared) | O(1) | Original array order is untouched | Correct, but far too slow for large arrays. |
| Optimized (hash set membership) | O(n) | O(n), for the set | Original array order is untouched | The standard answer when the original order must be preserved. |
| Further optimized (sort, then compare neighbors) | O(n log n) | O(1) extra, beyond the sort | Original array order is destroyed by sorting | Preferable when memory is tight and the array may be freely reordered. |

---

## 12. Key Takeaways

This problem is a clean example of the hash set membership pattern, and its further round shows the classic time versus space trade off between hashing and sorting.

### Common Mistakes

- Sorting the array when the original order actually needs to be preserved for a later step, without realizing the trade off being made.
- Using a data structure that also stores counts when only membership (has this value been seen before) is actually needed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single element or an empty array | Both trivially have no duplicate. |
| An array where every value is identical | Should return true the moment the second element is checked. |

### Interview Tips

Offer both the hash set and the sorting approach, and explain when each is preferable: hashing when the original order matters, sorting when memory is tight and reordering is acceptable.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid comparing every pair"**, think: a hash set answers membership in constant time, no complement or position needed.  
> If the interviewer says **"what if memory is limited"**, think: sort first, then only adjacent elements ever need to be compared.  
> If the interviewer says **"does the original order matter"**, think: hashing preserves it, sorting destroys it, ask which the situation actually requires.

### Interview Follow-up Questions

- Why does this problem only need a hash set, while Two Sum needed a hash map?
- How would you modify this to return the actual duplicate value instead of just true or false?
- How would you solve this using O(1) extra space if the values were guaranteed to fall within a known, bounded range?
- How would this change if you needed to detect a value appearing three or more times, not just twice?
- How would you adapt this to work on a stream of values where the full array is never available at once?

### Pattern Connections

- Two Sum, whose hash map based complement lookup is the direct, slightly more complex sibling of this problem's hash set based membership check.
- Contains Duplicate II and III, which extend this same idea with an added constraint on how far apart the duplicate indices are allowed to be.
- Any problem offering a hashing versus sorting trade off, where hashing favors speed and preserving order, and sorting favors memory when reordering is acceptable.
- Missing Number and similar array problems, which also benefit from recognizing whether a hash set, a sort, or a direct mathematical formula is the most appropriate tool.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(n) space. Further optimized: O(n log n) time, O(1) extra space.

---

## 13. Final Summary

- **Pattern:** hash set membership checking, the simplest possible form of "have I seen this before", plus a classic time-versus-space trade off against sorting.
- **Core Idea:** check each value against a hash set before inserting it, so any repeat is detected in a single linear pass; if memory is limited and reordering is acceptable, sorting first brings duplicates adjacent so a single neighbor-comparison pass suffices instead.
- **Time:** O(n squared) for the brute force, O(n) for the hash set version, O(n log n) for the sorting version.
- **Space:** O(1) for the brute force, O(n) for the hash set, O(1) extra for the sorting version.
- **Most Important Observation:** membership alone calls for a set, not a map, a simpler tool than the one Two Sum needed.
- **Interview Difficulty:** easy to write the brute force; offering both the hashing and sorting trade offs, and explaining when each applies, is what shows real understanding.
- **One line memory trick:** hash set for membership when order matters, sort and compare neighbors when memory is tight.

---

# Practice in the code editor

## Problem

Given an integer array nums, return true if any value appears at least twice in the array, and return false if every element is distinct.

Two elements count as a duplicate when they have equal values at different indices. The array may contain negative numbers and zero.

Notes:
- An array with a single element never has a duplicate.
- It does not matter how many times a value repeats or where the copies are. One repeated value is enough for true.

Input format: the first line contains n. The second line contains the n integers of nums separated by spaces.

Output format: print true if some value appears at least twice, otherwise print false.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,1]
Output: true
```

The element 1 occurs at the indices 0 and 3.
**Example 2**

```
Input:  nums = [1,2,3,4]
Output: false
```

All elements are distinct.
**Example 3**

```
Input:  nums = [1,1,1,3,3,4,3,2,4,2]
Output: true
```

Several values repeat, for example 1 appears three times.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^9 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Comparing every pair of elements works but revisits the same information many times over.

</details>

<details><summary>Hint 2</summary>

As you scan the array, keep track of every value you have already seen using a set.

</details>

<details><summary>Hint 3</summary>

The moment you encounter a value that is already in your set, you can immediately answer true without scanning the rest of the array.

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
    // Print "true" if any value appears at least twice, otherwise "false".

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
        // Print "true" if any value appears at least twice, otherwise "false".
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" if any value appears at least twice, otherwise "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" if any value appears at least twice, otherwise "false".

```

## Sample test cases

**Test 1**

Input:

```
4
1 2 3 1
```

Expected output:

```
true
```
**Test 2**

Input:

```
4
1 2 3 4
```

Expected output:

```
false
```
**Test 3**

Input:

```
10
1 1 1 3 3 4 3 2 4 2
```

Expected output:

```
true
```

