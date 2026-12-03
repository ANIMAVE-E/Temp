# Longest Consecutive Sequence

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: hash-table · Category: Hash Tables

> Brute force to optimized: sorting first versus a hash set that only expands from true run starts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-consecutive-sequence  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-consecutive-sequence

## 1. Problem Statement

Given an unsorted array of integers **nums**, return the length of the longest run of consecutive integers that appear somewhere in the array, in O(n) time.

![](../images/longest-consecutive-sequence/1784885319457-113889903.png)

*A hash set enables O(1) presence checks; only genuine run starts trigger a forward walk*

| Aspect | Detail |
|---|---|
| Input | nums, an unsorted integer array |
| Output | The length of the longest run of consecutive integers present anywhere in nums |
| Goal | Achieve this in O(n) time, which rules out sorting as the primary technique |
| Constraints | 0 <= nums.length <= 100000, -1000000000 <= nums[i] <= 1000000000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The problem explicitly demands O(n) time | Sorting, O(n log n), is disallowed as the primary technique; a hash-based approach is needed |
| Need O(1) membership checks, "is value v present" | A hash set of all values enables instant presence checks |
| Risk of recounting the same run multiple times | Only start counting from a genuine run start: a value whose predecessor is absent |

---

## 3. Understand the Problem

Given an unsorted array of integers **nums**, return the length of the longest run of consecutive integers that appear somewhere in the array, in O(n) time.

> **Analogy: The Longest Unbroken Run of Consecutive Ticket Numbers**
> 
> Like sifting through a scattered pile of numbered raffle tickets to find the longest unbroken run of consecutive numbers present in the pile, regardless of what order the tickets were originally handed out in.

![](../images/longest-consecutive-sequence/1784728368265-118430537.png)

*Find the longest run of consecutive values present anywhere in the unsorted array*

---

## 4. Understand with Examples

### Example: nums = [100, 4, 200, 1, 3, 2]

| Step | Result | Why |
|---|---|---|
| 1, 2, 3, 4 are all present and consecutive | a run of length 4 | Each value from 1 to 4 exists somewhere in nums, forming one unbroken consecutive chain |
| 100 and 200 are isolated, no neighbors present | do not extend any run | Neither 99 nor 101, and neither 199 nor 201, exist in nums, so 100 and 200 each form their own run of length 1 |
| Answer | 4 | The run 1, 2, 3, 4 is the longest consecutive run found |

### Example: nums = [0, 3, 7, 2, 5, 8, 4, 6, 0, 1]

| Step | Result | Why |
|---|---|---|
| 0 through 8 are all present (0 repeated, but that does not matter) | a run of length 9 | Every integer from 0 to 8 appears at least once in nums, so they all chain together into one run |
| Answer | 9 | This single run of 9 consecutive values, 0 through 8, is the longest present |

### Edge case: an empty array

With no elements at all, there is no run to measure, so the answer is **0**.

---

## 5. How Should We Think?

Before sorting, remember the problem explicitly forbids the O(n log n) that sorting would cost, so the real challenge is finding runs without ever putting the values in order first.

> 💡 **Building the Intuition**
> 
> Observation 1: A hash set answers "is this exact value present" in O(1), which is exactly what is needed to check whether a run continues to the next consecutive integer, without ever needing the values sorted.  
>   
> Observation 2: The naive way to use that set, starting a forward count from every value, would recount the same run once for every value inside it, since a run of length L would be independently walked L times, once from each of its members.  
>   
> Observation 3: A value is only the true start of its run when the value one less than it is absent from the set; every other value inside a run has a predecessor present, and is therefore not a fresh starting point.  
>   
> Observation 4: By only ever starting a forward count from a genuine run start, each value in the entire array is walked forward exactly once, as part of the one run it happens to start, or never, if it is not a start, keeping the total work across the whole array linear.  
>   
> Whenever an expensive-looking nested walk would recount the same structure multiple times, look for a cheap "is this a genuine starting point" check that lets each element be processed exactly once overall.

This is the classic amortized-linear trick behind many hash-set based array problems: an inner loop that looks like it could repeat work is actually bounded, in total across all outer iterations, by the size of the input, once double-counting is eliminated by a starting-point check.

---

## 6. Brute Force Solution

Sort the array first, then scan through it once, tracking the length of the current run of consecutive values and the longest one seen.

### Step by step algorithm

- Sort the array.
- Scan through it once, extending the current run whenever the next distinct value is exactly one more than the previous, and starting a new run otherwise.
- Track the longest run seen.

**python**

```python
def longest_consecutive(nums):
    if not nums:
        return 0
    nums = sorted(set(nums))                                  # sorting is the real cost here
    best = 1
    current = 1
    for i in range(1, len(nums)):
        if nums[i] == nums[i - 1] + 1:
            current += 1
            best = max(best, current)
        else:
            current = 1
    return best


if __name__ == "__main__":
    print(longest_consecutive([100, 4, 200, 1, 3, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int longestConsecutive(int[] nums) {
        if (nums.length == 0) return 0;
        int[] sorted = Arrays.stream(nums).distinct().sorted().toArray();  // sorting is the real cost here
        int best = 1, current = 1;
        for (int i = 1; i < sorted.length; i++) {
            if (sorted[i] == sorted[i - 1] + 1) {
                current++;
                best = Math.max(best, current);
            } else {
                current = 1;
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.longestConsecutive(new int[]{100, 4, 200, 1, 3, 2}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int longestConsecutive(vector<int>& nums) {
    if (nums.empty()) return 0;
    vector<int> sorted(nums.begin(), nums.end());
    sort(sorted.begin(), sorted.end());                              // sorting is the real cost here
    sorted.erase(unique(sorted.begin(), sorted.end()), sorted.end());
    int best = 1, current = 1;
    for (int i = 1; i < (int)sorted.size(); i++) {
        if (sorted[i] == sorted[i - 1] + 1) {
            current++;
            best = max(best, current);
        } else {
            current = 1;
        }
    }
    return best;
}

int main() {
    vector<int> nums = {100, 4, 200, 1, 3, 2};
    cout << longestConsecutive(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- sorted(set(nums)) removes duplicates before sorting, since a repeated value would otherwise incorrectly look like it might start a new run of its own.
- current resets to 1, not 0, every time the run breaks, since the value at the current position always counts as at least a run of length 1 by itself.
- best is updated with the running maximum after every extension of current, so the longest run is captured even if a later, shorter run follows it.

---

## 7. Analyze the Brute Force

Sorting correctly brings consecutive values next to each other, so scanning for runs afterward is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated entirely by the sort.  
> **Space:** O(n), for the sorted copy.

**Limitation:** the problem explicitly asks for O(n) time, which sorting alone cannot achieve, since sorting itself is already O(n log n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Sorting solves the problem correctly, but it does more work than necessary: it establishes a total order across every value, when all that is actually needed is "does the next consecutive integer exist", a question with only a few possible answers per value. A hash set answers that exact question in O(1) without ever needing a global order. The remaining risk is wasted, repeated work: walking forward from every single value would re-trace the same run multiple times. Restricting forward-walks to only genuine run starts, values whose predecessor is missing from the set, ensures every value is walked forward as part of at most one run, the one it actually starts, collapsing what looks like nested work into a true single pass over the array.

Put every value into a hash set for O(1) membership checks. Then, for every value, only begin counting a run starting from it if that value minus 1 is NOT in the set, meaning it is genuinely the start of some run, not the middle of a longer one that would be double counted. From each true start, count forward as far as consecutive values continue to exist in the set. Since every value is only ever counted once, as part of the one run it truly starts, the total work across every run combined is O(n).

---

## 9. Optimized Solution

A hash set of every value, only expanding forward from values that are genuine run starts.

### Dry run for nums = [100, 4, 200, 1, 3, 2]

| Value checked | Is it a run start (predecessor absent) | Action | Why |
|---|---|---|---|
| 100 | yes (99 absent) | count forward: only 100 present, run length 1 | Since 99 is not in the set, 100 has no predecessor and is a genuine, fresh starting point |
| 4 | no (3 is present) | skip, this is not a true start | 3 is already in the set, meaning 4 belongs to a run that some earlier value should start counting from instead |
| 200 | yes (199 absent) | count forward: only 200 present, run length 1 | 199 is absent, so 200 is its own isolated run start |
| 1 | yes (0 absent) | count forward: 1, 2, 3, 4 all present, run length 4 | 0 is absent, making 1 the genuine start of the run that continues through 2, 3, and 4 |

![](../images/longest-consecutive-sequence/1784728370146-66492730.png)

*Optimized: a hash set of values, expanding forward only from genuine run starts*

**python**

```python
def longest_consecutive(nums):
    num_set = set(nums)
    best = 0
    for num in num_set:
        if num - 1 not in num_set:                               # only start counting from a true run start
            length = 1
            while num + length in num_set:
                length += 1
            best = max(best, length)
    return best


if __name__ == "__main__":
    print(longest_consecutive([100, 4, 200, 1, 3, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int longestConsecutive(int[] nums) {
        Set<Integer> numSet = new HashSet<>();
        for (int num : nums) numSet.add(num);
        int best = 0;
        for (int num : numSet) {
            if (!numSet.contains(num - 1)) {                            // only start counting from a true run start
                int length = 1;
                while (numSet.contains(num + length)) length++;
                best = Math.max(best, length);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.longestConsecutive(new int[]{100, 4, 200, 1, 3, 2}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int longestConsecutive(vector<int>& nums) {
    unordered_set<int> numSet(nums.begin(), nums.end());
    int best = 0;
    for (int num : numSet) {
        if (!numSet.count(num - 1)) {                                 // only start counting from a true run start
            int length = 1;
            while (numSet.count(num + length)) length++;
            best = max(best, length);
        }
    }
    return best;
}

int main() {
    vector<int> nums = {100, 4, 200, 1, 3, 2};
    cout << longestConsecutive(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since every value is only ever visited as part of counting the one run it genuinely starts.  
> **Space:** O(n), for the hash set.

### Why This Works

Every value in the array belongs to exactly one maximal consecutive run, and that run has exactly one true starting value, the one whose predecessor is absent. Since the run-start check filters out every non-starting value before any forward walk begins, each run is only ever walked forward once, by its own unique starting value, so the sum of every inner loop's total iterations across the entire outer loop can never exceed the total number of distinct values, keeping the overall work linear.

| Condition | Meaning |
|---|---|
| Predecessor is not in the set | This value is a genuine run start; begin counting forward from here |
| Predecessor is in the set | This value belongs to a run that some earlier, smaller value already starts; skip it |

### Code walkthrough

- set(nums) deduplicates and enables O(1) membership checks in one step, replacing the sorted array's ordering with direct presence lookups.
- The run-start check is the single line responsible for keeping the algorithm linear overall, since without it every value would attempt its own full forward walk.
- The inner while loop only runs for as long as the current run genuinely continues, stopping the moment the next consecutive value is missing.
- best is updated with the running maximum after each run start finishes its full forward walk, capturing the true length of that specific run before moving to the next candidate start.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (sort based) | O(n log n) | O(n) | Correct, but slower than the O(n) the problem explicitly requires, dominated by the sort |
| Optimized (hash set with run-start check) | O(n) | O(n) | Every value is visited a constant number of times overall, since only true run starts trigger a forward walk |

---

## 11. Key Takeaways

The key insight is the "only start from a true run start" check, which guarantees that even though the inner while loop looks like it could repeat work, the total work summed across every outer iteration is still linear, since every value participates in exactly one run's counting.

### Common mistakes

- Omitting the "predecessor not in the set" check, which would recount the same run multiple times, once from every value inside it, turning the algorithm quadratic in the worst case, such as one giant run covering the whole array.
- Forgetting to deduplicate before or during processing, which does not break correctness here since a hash set naturally deduplicates, but is worth being aware of when reasoning about the algorithm's true behavior.
- Iterating over the original array instead of the deduplicated hash set when doing the run-start check, which does not break correctness but does redundant repeat checks for duplicate values.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| An empty array | Returns 0 immediately, since there are no values at all to form any run |
| An array with duplicate values | The hash set naturally collapses duplicates into a single entry, without affecting the correct run length |

### Interview tips

- Explain explicitly why the total work stays linear despite the nested-looking loop: every number is only ever the starting point of counting once, precisely because of the run-start check.

> **If The Interviewer Says This, Think This**
> 
> "Find the longest run or streak of consecutive values, in O(n)" points toward a hash set for O(1) presence checks, plus a run-start filter, predecessor absent, to guarantee every value is only ever walked once overall.

### Interview Follow-up Questions

- How would you also return the actual sequence, not just its length? Track the starting value alongside the best length found, then reconstruct the run by counting upward from that starting value once the best is known.
- What if the array were streamed and could not fit in memory all at once? A pure hash-set approach needs the whole set available; an external, sorted-merge based approach, or a different data structure with bounded memory, would be needed instead.
- How would this change if "consecutive" meant consecutive even numbers, or some other fixed step, instead of integers exactly 1 apart? The same hash set and run-start technique applies directly, just checking membership at value plus or minus the step size instead of plus or minus 1.

### Pattern Connections

- Same "hash set for O(1) presence checks" foundation as Two Sum and Contains Duplicate, applied here to detect chains instead of single matches or repeats.
- Same "only start from a genuine starting point to avoid redundant work" insight as sliding window problems that must avoid re-expanding an already-explored window.
- Same amortized-linear-total-work argument used to justify many union-find and graph traversal algorithms, where a nested-looking loop is bounded overall by marking visited or started elements.

> **Complexity Summary**
> 
> Brute force (sort based): O(n log n) time, O(n) space.  
> Optimized (hash set with run-start check): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Hash set membership checks combined with a run-start filter to guarantee linear total work
- **Core Idea:** Only begin counting a consecutive run from a value whose predecessor is absent from the set, ensuring every value is walked forward as part of at most one run
- **Time:** O(n)
- **Space:** O(n), for the hash set
- **Most Important Observation:** A forward-walk that looks like it could repeat work stays linear overall once restricted to genuine run starts
- **Interview Difficulty:** Medium
- **One-line memory trick:** Only start where the chain truly begins: no predecessor, no problem

---

# Practice in the code editor

## Problem

Given an unsorted array of integers nums, return the length of the longest consecutive elements sequence.

A consecutive elements sequence is a set of values x, x + 1, x + 2, ..., x + L - 1 that are all present in nums. The values do not need to be next to each other in the array, only consecutive in value. Duplicate values count only once. If nums is empty, the answer is 0.

You must write an algorithm that runs in O(n) time.

Input format: The first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces (it is empty when n is 0).

Output format: Print a single integer, the length of the longest consecutive elements sequence.

## Examples

**Example 1**

```
Input:  nums = [100,4,200,1,3,2]
Output: 4
```

The longest consecutive elements sequence is [1, 2, 3, 4]. Therefore its length is 4.
**Example 2**

```
Input:  nums = [0,3,7,2,5,8,4,6,0,1]
Output: 9
```

The values 0 through 8 are all present, which is 9 consecutive values. The repeated 0 counts once.
**Example 3**

```
Input:  nums = [1,2,0,1]
Output: 3
```

The values 0, 1 and 2 are present, so the longest run has length 3.

## Constraints

- `0 <= nums.length <= 10^5`
- `-10^9 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sorting first and scanning for runs would work but takes O(n log n), not the required O(n).

</details>

<details><summary>Hint 2</summary>

Put every number into a hash set for O(1) membership checks, then only start counting a run from a number that is the SMALLEST in its run, meaning (number - 1) is not present in the set.

</details>

<details><summary>Hint 3</summary>

From each such run-starting number, keep checking for the next consecutive value's presence in the set and extend the run length until the chain breaks; because every number is only ever the start of at most one run, the total work across all runs stays linear.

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
    // Print the length of the longest run of consecutive integers present
    // in nums (order in the array does not matter), in O(n) time.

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
        // Print the length of the longest run of consecutive integers present
        // in nums (order in the array does not matter), in O(n) time.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the length of the longest run of consecutive integers present
    # in nums (order in the array does not matter), in O(n) time.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the length of the longest run of consecutive integers present
// in nums (order in the array does not matter), in O(n) time.

```

## Sample test cases

**Test 1**

Input:

```
6
100 4 200 1 3 2
```

Expected output:

```
4
```
**Test 2**

Input:

```
10
0 3 7 2 5 8 4 6 0 1
```

Expected output:

```
9
```

