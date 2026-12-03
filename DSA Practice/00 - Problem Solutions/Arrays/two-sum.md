# Two Sum

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: arrays, hash-table · Category: Arrays

> Brute force to optimized: checking every pair versus a single pass hash map lookup.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/two-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/two-sum

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums and an integer target, return the indices of the two numbers that add up to target. Exactly one valid answer exists, and the same element cannot be used twice.

![](../images/two-sum/1784796738752-495303162.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given nums and target, find the two distinct indices whose values sum to target and return them. |
| Input | nums, an array of integers; target, an integer. |
| Output | An array of two indices, [i, j], such that nums[i] plus nums[j] equals target. |
| Constraints | 2 <= nums.length <= 10000, exactly one valid answer exists, the same element may not be used twice. |
| Requirements | This is a read-only search with a single pair of indices as output; there is no requirement on which of the two valid indices appears first. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | The complement-lookup pattern, remembering every value seen so far in a hash map so the value still needed to complete a pair can be checked in constant time. |
| Difficulty | Beginner |
| Tags | Arrays, Hash Table |
| Interview Focus | Recognizing this as the canonical, purest form of "have I seen this before", the same family of thinking already used for Happy Number's cycle detection and Fraction to Recurring Decimal's repeated-remainder detection. |

---

## 3. Understand the Problem

Given an array of integers **nums** and an integer **target**, return the indices of the two numbers that add up to target. Exactly one valid answer exists, and the same element cannot be used twice.

> **Analogy: Finding Two Puzzle Pieces That Fit**
> 
> Imagine a pile of puzzle pieces and a target shape formed by exactly two of them fitting together. Rather than trying every possible pair by hand, remembering which pieces have already been examined makes it possible to instantly recognize the matching piece the moment it shows up.

![](../images/two-sum/1784663512648-56604779.png)

*Find the two array values whose sum equals the target, return their indices*

---

## 4. Understand with Examples

### Example: nums = [2, 7, 11, 15], target = 9

| Step | Result |
|---|---|
| 2 + 7 equals 9 | match found at indices 0 and 1 |
| Answer | [0, 1] |

### Example: nums = [3, 2, 4], target = 6

| Step | Result |
|---|---|
| 2 + 4 equals 6 | match found at indices 1 and 2 |
| Answer | [1, 2] |

### Edge case: nums = [3, 3], target = 6

The same value can appear twice in the array as long as they are different elements. Here both 3s add up to 6, and since they occupy different indices (0 and 1), the answer is **[0, 1]**.

---

## 5. How Should We Think?

This problem is worth recognizing as the cleanest, most direct example of an idea already seen twice earlier in this sheet.

> 💡 **How Should We Think?**
> 
> Observation 1: For any single number in the array, the only thing that actually matters is whether its complement, target minus that number, has already appeared earlier in the array, not how it compares to every other individual number.  
>   
> Observation 2: This is exactly the same "have I seen this before" question already answered with a hash set for Happy Number, and with a hash map for Fraction to Recurring Decimal, just asking about a computed complement instead of a repeated value or remainder.  
>   
> Observation 3: Testing nums equal to [2, 7, 11, 15] with target 9 confirms it, by the time 7 is reached, its complement, 2, has already been recorded, so the pair is found the instant 7 is examined, with no need to look back through the array.  
>   
> Observation 4: A hash map from value to index answers "has this exact complement been seen, and if so, at which index" in one constant time operation, collapsing a pairwise comparison into a single pass.

Naming this explicitly as the same remember-and-check pattern already used twice before is what makes the hash map solution the obvious next step rather than something to search for from scratch.

---

## 6. Brute Force Solution

Check every possible pair of indices, adding the two values and comparing the sum against target.

### Step by step algorithm

- For every index i from 0 to n minus 1, look at every index j after i.
- Add nums[i] and nums[j].
- If the sum equals target, return [i, j].

![](../images/two-sum/1784663514547-143797916.png)

*Brute force: check the sum of every pair of indices*

**python**

```python
def two_sum(nums, target):
    n = len(nums)
    for i in range(n):                                     # try every index as the first number
        for j in range(i + 1, n):                            # try every later index as the second number
            if nums[i] + nums[j] == target:
                return [i, j]                                    # found the matching pair
    return []


if __name__ == "__main__":
    nums = [2, 7, 11, 15]
    target = 9
    print(two_sum(nums, target))
```

**java**

```java
import java.util.*;

public class Main {
    int[] twoSum(int[] nums, int target) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {                             // try every index as the first number
            for (int j = i + 1; j < n; j++) {                       // try every later index as the second number
                if (nums[i] + nums[j] == target) {
                    return new int[]{i, j};                             // found the matching pair
                }
            }
        }
        return new int[]{};
    }

    public static void main(String[] args) {
        int[] nums = {2, 7, 11, 15};
        int target = 9;
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.twoSum(nums, target)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> twoSum(vector<int>& nums, int target) {
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {                              // try every index as the first number
        for (int j = i + 1; j < n; j++) {                        // try every later index as the second number
            if (nums[i] + nums[j] == target) {
                return {i, j};                                       // found the matching pair
            }
        }
    }
    return {};
}

int main() {
    vector<int> nums = {2, 7, 11, 15};
    int target = 9;
    vector<int> result = twoSum(nums, target);
    cout << "[" << result[0] << ", " << result[1] << "]" << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop always starts at i plus 1, never revisiting an earlier index or pairing an index with itself, so every pair is checked exactly once.
- The sum is compared directly against target with no intermediate storage, since nothing about this pair needs to be remembered once it fails to match.
- The function returns the instant a match is found, so no unnecessary pairs are checked once the one valid answer has been located.

---

## 7. Analyze the Brute Force

This checks every possible pair, so it is guaranteed to find the one valid answer if it exists.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), for the two nested loops over every pair.  
> **Space:** O(1), no extra data structure is used.

**Limitation:** most of these pair comparisons are wasted work. For each number, what actually matters is whether its complement, target minus that number, has already been seen, not comparing it against every other number one at a time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every pair works but is wasteful: for a given number, only one specific other value, its complement, could ever complete a valid pair, yet every other number gets compared against it anyway.  
>   
> What stays the same as Happy Number and Fraction to Recurring Decimal: the underlying idea, remember what has already been encountered, then check a hash structure directly instead of scanning.  
>   
> What is different here: the value being checked is a computed complement, target minus the current number, rather than the current number or remainder itself.  
>   
> Can a hash map answer both "has the complement been seen" and "at what index" in one step: yes, mapping value to index serves both purposes with a single lookup.  
>   
> The core idea: walk the array once, and for every number, check the hash map for its complement before recording the current number, so an element is never paired with itself.

Walk through the array once, and for each value, first check whether its complement, target minus the current value, has already been recorded. If it has, the answer is found immediately. If not, record the current value and its index before moving on. A hash map gives constant time average lookups and insertions, turning the pairwise search into a single pass.

---

## 9. Optimized Solution

Keep a hash map from value to index. For each number, check the map for its complement before inserting the current number, so the same element is never paired with itself.

### Dry run for nums = [2, 7, 11, 15], target = 9

| Index | Value | Complement needed | In map already | Action |
|---|---|---|---|---|
| 0 | 2 | 7 | no | store 2 to index 0 |
| 1 | 7 | 2 | yes, at index 0 | return [0, 1] |

![](../images/two-sum/1784663516052-424625906.png)

*Optimized: one pass, checking the hash map for the complement before storing*

**python**

```python
def two_sum(nums, target):
    seen = {}                                               # maps a value already visited to its index
    for i, num in enumerate(nums):
        complement = target - num
        if complement in seen:
            return [seen[complement], i]                        # complement was already seen, pair found
        seen[num] = i                                         # record this value for future lookups
    return []


if __name__ == "__main__":
    nums = [2, 7, 11, 15]
    target = 9
    print(two_sum(nums, target))
```

**java**

```java
import java.util.*;

public class Main {
    int[] twoSum(int[] nums, int target) {
        Map<Integer, Integer> seen = new HashMap<>();             // maps a value already visited to its index
        for (int i = 0; i < nums.length; i++) {
            int complement = target - nums[i];
            if (seen.containsKey(complement)) {
                return new int[]{seen.get(complement), i};              // complement was already seen, pair found
            }
            seen.put(nums[i], i);                                    // record this value for future lookups
        }
        return new int[]{};
    }

    public static void main(String[] args) {
        int[] nums = {2, 7, 11, 15};
        int target = 9;
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.twoSum(nums, target)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> twoSum(vector<int>& nums, int target) {
    unordered_map<int, int> seen;                              // maps a value already visited to its index
    for (int i = 0; i < (int)nums.size(); i++) {
        int complement = target - nums[i];
        auto it = seen.find(complement);
        if (it != seen.end()) {
            return {it->second, i};                                 // complement was already seen, pair found
        }
        seen[nums[i]] = i;                                        // record this value for future lookups
    }
    return {};
}

int main() {
    vector<int> nums = {2, 7, 11, 15};
    int target = 9;
    vector<int> result = twoSum(nums, target);
    cout << "[" << result[0] << ", " << result[1] << "]" << endl;
    return 0;
}
```

### Why This Works

This works because checking the map for the complement happens before the current value is stored, so a number can never be paired with itself, and because the map only ever needs to hold values from earlier in the scan, if the complement for the current number exists anywhere in the array, it is guaranteed to already be in the map by the time it is needed, since the problem guarantees exactly one valid pair exists.

| Case | What Happens | Result |
|---|---|---|
| The current number's complement is not yet in the map | The current number and its index are recorded for future lookups | The scan continues, this number is now available as a future complement match |
| The current number's complement is already in the map | The stored index and the current index together form the answer | The function returns immediately, no further scanning needed |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant time average hash map operations.  
> **Space:** O(n), for the hash map, which in the worst case stores nearly every element.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every pair) | O(n squared) | O(1) | Not applicable, only the one valid pair of indices matters, in either order | Correct, but wastes effort on pairs that could never match once the complement idea is available. |
| Optimized (hash map from value to index) | O(n) | O(n), for the hash map | Not applicable, only the one valid pair of indices matters, in either order | The standard answer, a genuine complexity class improvement with a single pass. |

---

## 11. Key Takeaways

This problem is the standard introduction to trading space for time: a single hash map turns an O(n squared) pairwise search into a linear scan, and this exact pattern (remember what has been seen, check a computed complement) reappears throughout array and string problems that ask for a pair, a subarray, or a substring matching some condition.

### Common Mistakes

- Inserting the current value into the map before checking for its complement, which would incorrectly let an element pair with itself.
- Returning the values themselves instead of their indices, which is what the problem actually asks for.
- Assuming the array is sorted. It is not, so index order in the answer does not need to match value order.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Duplicate values at different indices, such as nums = [3, 3], target = 6 | Still a valid pair, since they occupy different indices. |
| Negative numbers and negative targets | The hash map approach handles these without any special casing. |

### Interview Tips

Start by stating the brute force and its O(n squared) cost, then motivate the hash map by asking "what do I actually need to know about the numbers I have already seen"; also mention that if the array were already sorted, a two pointer approach would also solve this in O(n) time with O(1) extra space, the pattern used by the related "Two Sum II, sorted input" variant.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every pair"**, think: remember what has been seen and check for a computed complement, exactly like Happy Number's cycle detection.  
> If the interviewer says **"what if the array were sorted"**, think: a two pointer approach solves this in O(n) time and O(1) extra space instead.  
> If the interviewer says **"what if there were multiple valid pairs"**, think: the same hash map approach extends naturally, collecting every match instead of returning on the first one.

### Interview Follow-up Questions

- Why must the complement be checked before the current value is inserted into the map, not after?
- How would you solve this in O(1) extra space if the array were already sorted?
- How would you adapt this to return all pairs that sum to target, not just one?
- How would you extend this to Three Sum, where three numbers must sum to a target instead of two?
- What would change if the array could contain duplicate values that should each only be used once?

### Pattern Connections

- Happy Number and Fraction to Recurring Decimal, whose hash-based "have I seen this before" cycle and repeat detection are the direct ancestors of this problem's complement lookup.
- Three Sum and Four Sum, which extend this same idea to more numbers, often combined with sorting and two pointers instead of a pure hash map.
- Subarray Sum Equals K, which reuses this exact complement-in-a-hash-map idea, just applied to running prefix sums instead of individual values.
- Any problem asking for a pair, subarray, or substring satisfying a sum or difference condition, where a hash map of previously seen values or prefixes is almost always the fastest approach.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** the complement-lookup pattern, remembering every value seen so far in a hash map so the value still needed to complete a pair can be checked in constant time.
- **Core Idea:** for each number, check whether its complement, target minus that number, is already in a hash map before recording the current number, turning a pairwise comparison into a single linear pass.
- **Time:** O(n squared) for the brute force, O(n) for the optimized version.
- **Space:** O(1) for the brute force, O(n) for the optimized version, to hold the hash map.
- **Most Important Observation:** this is the purest form of "have I seen this before", checking a computed complement instead of a raw repeated value.
- **Interview Difficulty:** easy to write the brute force; immediately reaching for a hash map and correctly ordering the check-then-insert steps is what shows real understanding.
- **One line memory trick:** check the complement in the map first, then store the current value, one pass, one hash map.

---

# Practice in the code editor

## Problem

Given an array of integers nums and an integer target, return indices of the two numbers such that they add up to target.

You may assume that each input would have exactly one solution, and you may not use the same element twice. The two indices must be different, although the values stored at them may be equal (for example nums = [3, 3] with target = 6).

Indices are 0-based. LeetCode accepts the two indices in any order, but this page asks for the smaller index first.

Input format: the first line contains two integers n and target separated by a space. The second line contains the n integers of nums separated by single spaces.

Output format: print the two indices on one line, the smaller index first, separated by a single space.

Follow-up: Can you come up with an algorithm that is less than O(n^2) time complexity?

## Examples

**Example 1**

```
Input:  nums = [2,7,11,15], target = 9
Output: [0,1]
```

Because nums[0] + nums[1] == 9, we return [0, 1].
**Example 2**

```
Input:  nums = [3,2,4], target = 6
Output: [1,2]
```

nums[1] + nums[2] = 2 + 4 = 6. Index 0 cannot be used twice to form 3 + 3.
**Example 3**

```
Input:  nums = [3,3], target = 6
Output: [0,1]
```

The two 3's are different elements at indices 0 and 1, and 3 + 3 = 6.

## Constraints

- `2 <= nums.length <= 10^4`
- `-10^9 <= nums[i] <= 10^9`
- `-10^9 <= target <= 10^9`
- `Only one valid answer exists`

## Hints

<details><summary>Hint 1</summary>

Checking every pair of indices directly works, but scans the same information repeatedly.

</details>

<details><summary>Hint 2</summary>

As you scan the array once, for each number ask: have I already seen the OTHER number needed to reach target?

</details>

<details><summary>Hint 3</summary>

A hash map from value to index lets you answer that question in constant time, storing each number's index as you go so it's available for a future complement check.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long target;
    cin >> n >> target;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the two indices (space-separated) whose values sum to target.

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
        long target = sc.nextLong();
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the two indices (space-separated) whose values sum to target.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the two indices (space-separated) whose values sum to target.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the two indices (space-separated) whose values sum to target.

```

## Sample test cases

**Test 1**

Input:

```
4 9
2 7 11 15
```

Expected output:

```
0 1
```
**Test 2**

Input:

```
3 6
3 2 4
```

Expected output:

```
1 2
```
**Test 3**

Input:

```
2 6
3 3
```

Expected output:

```
0 1
```

