# Summary Ranges

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: array, intervals · Category: Intervals

> A single left-to-right pass detecting and formatting maximal consecutive runs in a sorted, unique array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/summary-ranges  
Code editor: https://algorithmxlr8.io/solve-dsa/summary-ranges

## 1. Problem Statement

**Problem Summary:** Given a sorted array of unique integers nums, return the smallest sorted list of ranges that exactly covers all the numbers in the array. Each range [a,b] should be represented as "a->b" if a is not equal to b, or just "a" if a equals b.

![](../images/summary-ranges/1785420285113-903330907.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, a sorted array of unique integers |
| Output | A list of range strings covering exactly the given numbers |
| Goal | Group consecutive runs of integers into ranges in a single pass |
| Constraints | 0 <= nums.length <= 20, sorted, unique |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sorted array" plus "group consecutive runs" | A single left-to-right pass, extending the current range while consecutive |
| Each range is maximal (cannot be extended further) | Close a range only when the next element breaks consecutiveness |

---

## 3. Understand the Problem

Since nums is sorted and each value is unique, a "run" of consecutive integers is simply a maximal stretch where each element is exactly one more than the previous. Identifying these runs and formatting each as either a single value or a range covers the array exactly.

> **Analogy: Summarizing Attendance by Consecutive Days Present**
> 
> Picture a list of the specific days someone attended an event, and wanting a compact summary like "Day 1 to 3, Day 5, Day 7 to 8" instead of listing every single day. Grouping consecutive days together, and listing lone days by themselves, gives the shortest accurate summary.

![](../images/summary-ranges/1785420286852-271286315.png)

*Extend the current range while the next number is exactly one more; otherwise close it and start fresh*

---

## 4. Understand with Examples

### Example: nums = [0, 1, 2, 4, 5, 7]

Result: ["0->2", "4->5", "7"]. 0,1,2 form one range; 4,5 form another; 7 stands alone.

---

## 5. How Should We Think?

Before checking every possible sub-range for consecutiveness, notice that a single left-to-right scan naturally identifies each maximal consecutive run: extend the current range as long as the next value continues it, and close it the moment it does not.

> 💡 **Building the Intuition**
> 
> Observation 1: Since nums is sorted and unique, checking if the next element continues the current run is just a single comparison: nums[j+1] equals nums[j] + 1.  
>   
> Observation 2: Extending a pointer j forward while this holds correctly finds the END of the current maximal run in one pass.  
>   
> Observation 3: Once the run ends (or the array ends), format it as "start" if start equals end, or "start->end" otherwise, and move to start the next run from the following element.  
>   
> Observation 4: A single index sweeping through nums, always finding and formatting the next maximal run, covers the entire array in O(n) time.

This leads to a single pass: for each starting position, extend forward while consecutive, format the resulting run, and continue from the next unprocessed position.

---

## 6. Brute Force Solution

For every possible starting position, check how far the consecutive run extends by scanning forward, then move past it and repeat, effectively the same idea but framed as explicitly re-deriving each run's boundary from scratch.

### Step by step algorithm

- Start at the first unprocessed index.
- Scan forward from there, checking one comparison at a time, until consecutiveness breaks.
- Format the found range and repeat from the next unprocessed index.

**python**

```python
def summary_ranges_brute(nums):
    n = len(nums)
    result = []
    i = 0
    while i < n:
        j = i
        while j + 1 < n and nums[j + 1] == nums[j] + 1:   # scan forward for the run's end
            j += 1
        result.append(str(nums[i]) if i == j else f'{nums[i]}->{nums[j]}')
        i = j + 1
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<String> summaryRangesBrute(int[] nums) {
        List<String> result = new ArrayList<>();
        int n = nums.length, i = 0;
        while (i < n) {
            int j = i;
            while (j + 1 < n && nums[j + 1] == nums[j] + 1) j++;    // scan forward for the run's end
            result.add(i == j ? String.valueOf(nums[i]) : nums[i] + "->" + nums[j]);
            i = j + 1;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> summaryRangesBrute(vector<int>& nums) {
    vector<string> result;
    int n = nums.size(), i = 0;
    while (i < n) {
        int j = i;
        while (j + 1 < n && nums[j + 1] == nums[j] + 1) j++;        // scan forward for the run's end
        result.push_back(i == j ? to_string(nums[i]) : to_string(nums[i]) + "->" + to_string(nums[j]));
        i = j + 1;
    }
    return result;
}
```

### Why the code is written this way

- This directly and correctly identifies each maximal consecutive run using a nested scan.
- This is already essentially the optimal single-pass approach; there is no meaningfully slower "brute force" alternative for this particular problem, since the direct approach is already O(n).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), since the inner scan across all runs together only ever advances forward through the array once.  
> **Space:** O(1) extra beyond the output.

**Note:** for this particular problem, the natural direct approach is already the optimal O(n) solution; there is no separate slower brute force to meaningfully improve upon, since checking consecutiveness fundamentally requires examining each element once.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since the natural approach is already O(n), "optimizing" here means writing the single-pass logic as cleanly and directly as possible, tracking just a start-of-run index and extending it forward.  
>   
> Maintain a start index, and an inner pointer that extends forward while nums[pointer+1] equals nums[pointer]+1; once it stops, format the run using the start and current pointer positions.  
>   
> Moving to the next run means resuming immediately after the just-closed run's end, ensuring the whole array is covered in one continuous pass.  
>   
> The core idea: a single index sweep, tracking run starts and using a direct comparison to detect run continuation.

Maintain a start index for the current run. Extend forward while consecutive. Format the run once it ends, and continue from the next index, until the whole array is processed.

---

## 9. Optimized Solution

### Dry run for nums = [0, 1, 2, 4, 5, 7]

| Run start | Extends to | Formatted |
|---|---|---|
| 0 | 2 (0,1,2 consecutive) | "0->2" |
| 4 | 5 (4,5 consecutive) | "4->5" |
| 7 | 7 (no continuation) | "7" |

![](../images/summary-ranges/1785420289792-305031156.png)

*A single pass extends the current run while consecutive, closing and formatting it otherwise*

**python**

```python
def summary_ranges(nums):
    result = []
    i = 0
    n = len(nums)
    while i < n:
        start = i
        while i + 1 < n and nums[i + 1] == nums[i] + 1:    # extend while consecutive
            i += 1
        result.append(str(nums[start]) if start == i else f'{nums[start]}->{nums[i]}')
        i += 1
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<String> summaryRanges(int[] nums) {
        List<String> result = new ArrayList<>();
        int n = nums.length, i = 0;
        while (i < n) {
            int start = i;
            while (i + 1 < n && nums[i + 1] == nums[i] + 1) i++;    // extend while consecutive
            result.add(start == i ? String.valueOf(nums[start]) : nums[start] + "->" + nums[i]);
            i++;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> summaryRanges(vector<int>& nums) {
    vector<string> result;
    int n = nums.size(), i = 0;
    while (i < n) {
        int start = i;
        while (i + 1 < n && nums[i + 1] == nums[i] + 1) i++;        // extend while consecutive
        result.push_back(start == i ? to_string(nums[start]) : to_string(nums[start]) + "->" + to_string(nums[i]));
        i++;
    }
    return result;
}
```

### Why This Works

Because nums is sorted and unique, a run of consecutive integers is exactly a maximal stretch where each successive value increases by exactly 1. The single pointer sweep correctly identifies the exact boundaries of every such run in one pass, since once consecutiveness breaks, that position can never be part of the current run, and the very next unprocessed index always begins a genuinely new run.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra beyond the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Single-pass run detection | O(n) | O(1) extra | The natural, optimal, and expected solution. |

---

## 11. Key Takeaways

Summary Ranges is a clean introduction to detecting and formatting maximal consecutive runs in a sorted array, a building block for many interval-related problems.

### Common Mistakes

- Forgetting the special case where a run has length 1, which should be formatted as just the number, not "n->n".
- Off-by-one errors in the inner extension loop, either skipping the last element of a run or including one extra.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| nums is empty | Returns an empty list. |
| All elements are consecutive | Returns a single range covering the entire array. |

### Interview Tips

This problem is a good warm-up for interval-merging problems; stating "a run ends exactly where consecutiveness breaks" clearly frames the single-pass approach.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"group consecutive values from a sorted array"**, think: single pass, extend while consecutive, close and format otherwise.

### Interview Follow-up Questions

- How would you adapt this if nums could contain duplicates?
- How would this generalize to Merge Intervals, where inputs are already ranges instead of individual values?

### Pattern Connections

- Merge Intervals, a direct generalization of this same "extend while overlapping/consecutive" idea to interval inputs.
- Any "find maximal consecutive runs" problem in a sorted sequence.

> **Complexity Summary**
> 
> The single-pass approach runs in O(n) time and O(1) extra space, the natural and optimal solution for this problem.

---

## 12. Final Summary

- **Pattern:** single-pass detection of maximal consecutive runs in a sorted array.
- **Core Idea:** extend the current run while the next value is exactly one more; format and close it once consecutiveness breaks.
- **Time:** O(n).
- **Space:** O(1) extra beyond the output.
- **Most Important Observation:** in a sorted, unique array, a "run" is exactly a maximal stretch of successive integers.
- **Interview Difficulty:** an accessible warm-up for interval-based problems.
- **One line memory trick:** extend while next equals current+1; close and format otherwise.

---

# Practice in the code editor

## Problem

You are given a sorted unique integer array nums.

A range [a,b] is the set of all integers from a to b (inclusive).

Return the smallest sorted list of ranges that cover all the numbers in the array exactly. That is, each element of nums is covered by exactly one of the ranges, and there is no integer x such that x is in one of the ranges but not in nums.

Each range [a,b] in the list should be output as:
- "a->b" if a != b
- "a" if a == b

Values can be as large as 2^31 - 1 or as small as -2^31, so be careful with overflow when checking whether two neighbours differ by exactly 1.

Input format: The first line contains the integer n, the length of nums. The second line contains the n integers of nums in increasing order separated by spaces. When n is 0 there are no numbers.

Output format: Print each range on its own line, in increasing order. When nums is empty nothing is printed.

## Examples

**Example 1**

```
Input:  nums = [0,1,2,4,5,7]
Output: ["0->2","4->5","7"]
```

The ranges are: [0,2] written as "0->2", [4,5] written as "4->5", and [7,7] written as "7".
**Example 2**

```
Input:  nums = [0,2,3,4,6,8,9]
Output: ["0","2->4","6","8->9"]
```

The ranges are: [0,0] written as "0", [2,4] written as "2->4", [6,6] written as "6", and [8,9] written as "8->9".

## Constraints

- `0 <= nums.length <= 20`
- `-2^31 <= nums[i] <= 2^31 - 1`
- `All the values of nums are unique`
- `nums is sorted in ascending order`

## Hints

<details><summary>Hint 1</summary>

Extend the current run while the next value equals the current plus 1.

</details>

<details><summary>Hint 2</summary>

Format each run as "a" if it is a single value, or "a->b" otherwise.

</details>

<details><summary>Hint 3</summary>

Continue from the next unprocessed index.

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
    // Print each range on its own line.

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
        // Print each range on its own line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split())) if n > 0 else []

    # Write your solution here.
    # Print each range on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = n > 0 ? data[1].split(/\s+/).map(Number) : [];

// Write your solution here.
// Print each range on its own line.

```

## Sample test cases

**Test 1**

Input:

```
6
0 1 2 4 5 7
```

Expected output:

```
0->2
4->5
7
```

