# Contains Duplicate II

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: hash-table · Category: Hash Tables

> Brute force to optimized: checking every nearby pair versus a hash map of most recent indices.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/contains-duplicate-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/contains-duplicate-ii

## 1. Problem Statement

Given an integer array **nums** and an integer **k**, return true if there are two distinct indices i and j such that nums[i] equals nums[j] and the absolute difference between i and j is at most k.

![](../images/contains-duplicate-ii/1784885185200-75791508.png)

*Track each value's most recent index seen so far, checking the distance on every repeat*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array, and k, a non-negative integer |
| Output | true if two distinct indices i, j exist with nums[i] equal to nums[j] and \|i - j\| at most k, false otherwise |
| Goal | Check this in a single linear pass, instead of comparing every nearby pair directly |
| Constraints | 1 <= nums.length <= 100000, -1000000000 <= nums[i] <= 1000000000, 0 <= k <= 100000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need a repeated value AND a distance constraint between its occurrences | Track each value's most recent index seen so far, not just whether it was seen |
| Only the closest prior occurrence of a value ever matters | Overwrite the recorded index every time a value is seen, discarding older occurrences |
| n and k can both be large | A single O(n) hash map pass replaces an O(n times k) nearby-pair scan |

---

## 3. Understand the Problem

Given an integer array **nums** and an integer **k**, return true if there are two distinct indices i and j such that nums[i] equals nums[j] and the absolute difference between i and j is at most k.

> **Analogy: Spotting a Repeat Visitor Within a Short Time Window**
> 
> Like checking a sign in sheet for any name that appears twice within a limited number of entries of each other, rather than caring whether that name ever repeats anywhere at all in the whole sheet.

![](../images/contains-duplicate-ii/1784728245153-247731332.png)

*Find any repeated value whose two occurrences are close enough together in the array*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 1], k = 3

| Step | Result | Why |
|---|---|---|
| 1 appears at indices 0 and 3, a distance of 3 | exactly at the allowed limit | The absolute difference between indices 0 and 3 is exactly 3, which satisfies "at most k" when k is 3 |
| Answer | true | A pair of equal values exists whose index distance does not exceed k |

### Example: nums = [1, 0, 1, 1], k = 1

| Step | Result | Why |
|---|---|---|
| 1 appears at indices 2 and 3, a distance of 1 | within the allowed limit | Indices 2 and 3 are adjacent, a distance of 1, which satisfies "at most k" when k is 1 |
| Answer | true | At least one valid nearby duplicate pair exists |

### Edge case: nums = [1, 2, 3, 1, 2, 3], k = 2

Every repeated value here (1, 2, and 3) is exactly 3 apart, further than the allowed distance of 2, so the answer is **false**.

---

## 5. How Should We Think?

Before checking pairs directly, notice that only one piece of information about a value's history ever matters at any point: where did it most recently appear, not every place it has ever appeared.

> 💡 **Building the Intuition**
> 
> Observation 1: If a value repeats several times in the array, the gap between two consecutive occurrences is always smaller than or equal to the gap between occurrences that are further apart, so the most recent prior occurrence is always the best, smallest-distance, candidate to compare against.  
>   
> Observation 2: This means there is never a need to remember every past index a value appeared at; remembering just the single most recent one is always sufficient to correctly answer the distance question.  
>   
> Observation 3: A hash map from value to its most recent index gives an O(1) lookup for "was this value seen before, and if so, how far back", replacing a scan of up to k positions with a single map access.  
>   
> Observation 4: Every value's recorded index must be updated after each check, even when the check fails, since a later occurrence of that value should compare against this occurrence, not some even older one.  
>   
> Whenever only the nearest prior occurrence of something matters, not its full history, a single hash map tracking "most recent index seen" turns a windowed pairwise scan into one linear pass.

This same "only the most recent matters" insight is what makes many nearby-duplicate and sliding-window-adjacent problems solvable in O(n), once it is recognized that older occurrences are strictly dominated by newer ones for this specific kind of distance check.

---

## 6. Brute Force Solution

Check every pair of indices within distance k of each other directly, comparing their values.

### Step by step algorithm

- For every index i, check every index j within k positions after it.
- If nums[i] equals nums[j], a valid duplicate has been found.

**python**

```python
def contains_nearby_duplicate(nums, k):
    n = len(nums)
    for i in range(n):
        for j in range(i + 1, min(i + k, n - 1) + 1):              # only checks positions within distance k
            if nums[i] == nums[j]:
                return True
    return False


if __name__ == "__main__":
    print(contains_nearby_duplicate([1, 2, 3, 1], 3))
```

**java**

```java
import java.util.*;

public class Main {
    boolean containsNearbyDuplicate(int[] nums, int k) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j <= Math.min(i + k, n - 1); j++) {       // only checks positions within distance k
                if (nums[i] == nums[j]) return true;
            }
        }
        return false;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.containsNearbyDuplicate(new int[]{1, 2, 3, 1}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool containsNearbyDuplicate(vector<int>& nums, int k) {
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j <= min(i + k, n - 1); j++) {              // only checks positions within distance k
            if (nums[i] == nums[j]) return true;
        }
    }
    return false;
}

int main() {
    vector<int> nums = {1, 2, 3, 1};
    cout << (containsNearbyDuplicate(nums, 3) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop's upper bound, min(i + k, n - 1), stops the search from ever looking beyond either k positions ahead or the actual end of the array, whichever comes first.
- The inner loop starts at j = i + 1, never checking index i against itself, since the problem requires two distinct indices.
- The function returns true the instant any qualifying pair is found, since only the existence of one such pair matters, not how many exist.

---

## 7. Analyze the Brute Force

Every pair within the allowed distance is directly checked, so any valid nearby duplicate is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n times k), checking up to k positions ahead for every index.  
> **Space:** O(1) extra, no additional structure is used.

**Limitation:** for a large k, this approaches O(n squared), when tracking each value's most recent position seen so far could answer the same question in a single linear pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's cost comes directly from re-scanning up to k positions ahead for every single index, repeating a very similar check over and over as the window slides forward by one each time. But the actual question at each index, "does this value already appear within the last k positions", does not need to re-derive an entire nearby window from scratch, it only needs one fact: where did this exact value last appear, if at all? A hash map keyed by value, storing the most recently seen index, answers that in O(1), replacing an up-to-k-length inner scan with a single lookup and a single arithmetic comparison. The map is updated after every check, always keeping the most recent index for each value, since that is the only occurrence that could ever be the closest match for a future repeat.

Keep a hash map from value to the most recent index it was seen at. Walk through the array once; for each value, if it has been seen before, check whether the current index minus that recorded index is at most k. Either way, update the map with the current index, since only the most recent occurrence of a value can ever matter for future comparisons.

---

## 9. Optimized Solution

A hash map tracking each value's most recent index, checked and updated in a single pass.

### Dry run for nums = [1, 2, 3, 1], k = 3

| Index | Value | Previously seen at | Action | Why |
|---|---|---|---|---|
| 0 | 1 | never | record 1 at index 0 | This is the first time value 1 appears, so there is nothing yet to compare it against |
| 1 | 2 | never | record 2 at index 1 | A different, previously unseen value simply gets its own fresh entry |
| 2 | 3 | never | record 3 at index 2 | Another new value, recorded independently of 1 and 2 |
| 3 | 1 | index 0 | distance is 3 minus 0 equals 3, within k, return true | Value 1 was last seen at index 0, and the gap of 3 does not exceed k, so this pair satisfies the requirement |

![](../images/contains-duplicate-ii/1784728247155-756194112.png)

*Optimized: track each value's most recent index, check the distance on every repeat*

**python**

```python
def contains_nearby_duplicate(nums, k):
    last_seen = {}
    for i, num in enumerate(nums):
        if num in last_seen and i - last_seen[num] <= k:
            return True                                              # a nearby repeat was found
        last_seen[num] = i                                             # always keep the most recent index
    return False


if __name__ == "__main__":
    print(contains_nearby_duplicate([1, 2, 3, 1], 3))
```

**java**

```java
import java.util.*;

public class Main {
    boolean containsNearbyDuplicate(int[] nums, int k) {
        Map<Integer, Integer> lastSeen = new HashMap<>();
        for (int i = 0; i < nums.length; i++) {
            if (lastSeen.containsKey(nums[i]) && i - lastSeen.get(nums[i]) <= k) {
                return true;                                                 // a nearby repeat was found
            }
            lastSeen.put(nums[i], i);                                          // always keep the most recent index
        }
        return false;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.containsNearbyDuplicate(new int[]{1, 2, 3, 1}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool containsNearbyDuplicate(vector<int>& nums, int k) {
    unordered_map<int, int> lastSeen;
    for (int i = 0; i < (int)nums.size(); i++) {
        if (lastSeen.count(nums[i]) && i - lastSeen[nums[i]] <= k) {
            return true;                                                   // a nearby repeat was found
        }
        lastSeen[nums[i]] = i;                                               // always keep the most recent index
    }
    return false;
}

int main() {
    vector<int> nums = {1, 2, 3, 1};
    cout << (containsNearbyDuplicate(nums, 3) ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant time average map operations.  
> **Space:** O(min(n, number of distinct values)), for the map of most recent indices.

### Why This Works

Because last_seen always holds the most recent index for each value, the moment a repeat is found, the distance being checked is automatically the smallest possible distance to any earlier occurrence of that value. If even that closest occurrence fails the distance check, every other, more distant occurrence of the same value would fail it too, so checking only the most recent one is not just convenient, it is provably sufficient to catch every valid nearby duplicate.

| Situation | Conclusion |
|---|---|
| Current index minus last seen index is at most k | A valid nearby duplicate exists; return true immediately |
| Current index minus last seen index is more than k | This particular pair does not qualify, but the index is still updated in case a closer repeat appears later |

### Code walkthrough

- enumerate(nums), or the indexed for loop, gives both the value and its index together, since both are needed simultaneously for the distance check.
- The lookup and distance check happens before any update to the map, so the comparison always uses the prior recorded index, not the current one.
- last_seen[num] = i runs unconditionally after the check, whether or not a match was found, since this index must become the new "most recent" reference for any future occurrence of this value.
- The function returns false only after the entire array has been scanned without any qualifying pair ever being found, confirming no valid nearby duplicate exists anywhere.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every pair within distance k) | O(n times k) | O(1) | Every index rescans up to k positions ahead, approaching O(n squared) for large k |
| Optimized (hash map of most recent index) | O(n) | O(min(n, distinct values)) | A single pass, one O(1) average lookup and update per element |

---

## 11. Key Takeaways

Tracking only the most recent occurrence of each value, rather than every occurrence, is the key simplification here, since only the closest prior repeat could ever satisfy the distance constraint.

### Common mistakes

- Storing every past index of a value in a list and checking all of them, when only the single most recent one is ever relevant, which wastes both time and memory.
- Forgetting to update the recorded index for a value even when the current check fails, which would cause a stale, too-far-back index to incorrectly be used in a future comparison.
- Confusing the distance constraint's direction, checking for a distance strictly less than k instead of at most k, which incorrectly rejects pairs exactly at the allowed limit.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k equal to 0 | Only truly identical indices could ever match, which is never true since i and j must be distinct, so the answer is always false |
| k large enough to cover the entire array | Reduces to simply checking whether any duplicate value exists at all, regardless of position |

### Interview tips

- Mention the alternative sliding window hash set approach, maintaining a set of the last k elements, adding the new one and removing the one that falls out of range, as an equally valid technique with the same asymptotic complexity.

> **If The Interviewer Says This, Think This**
> 
> "Duplicate values within a distance or window constraint" points toward tracking the most recent index, or maintaining a sliding window set, per value, instead of rescanning a window for every position.

### Interview Follow-up Questions

- How would you solve Contains Duplicate III, which also bounds how close in value, not just index, two elements must be? A sliding window combined with a sorted structure, like a balanced BST or bucket-based approach, is needed, since a plain hash map can no longer answer "is there a value within a numeric range" in O(1).
- What if k could be negative or the array could be empty? A negative k would make the distance condition impossible to satisfy, always false, and an empty array trivially also returns false, both handled naturally without special-casing since the loop simply would not execute meaningfully.
- Could this be solved with a sliding window of a hash set instead of a hash map of indices? Yes: maintain a set of the last k elements, checking for membership before adding the new element and removing the element that falls out of the window, an equally valid O(n) alternative.

### Pattern Connections

- Same "track only the most recent relevant occurrence" insight as many sliding-window and nearest-neighbor style array problems.
- Same hash-map-based single-pass technique as Two Sum and the simpler, no-distance-constraint version of Contains Duplicate.
- Directly extends into Contains Duplicate III, which adds a value-closeness constraint on top of this problem's index-closeness constraint.

> **Complexity Summary**
> 
> Brute force: O(n times k) time, O(1) space.  
> Optimized: O(n) time, O(min(n, distinct values)) space.

---

## 12. Final Summary

- **Pattern:** Hash map tracking each value's most recent index, checked in a single pass
- **Core Idea:** Only the closest prior occurrence of a repeated value can ever satisfy a distance constraint, so tracking just the most recent index per value is always sufficient
- **Time:** O(n)
- **Space:** O(min(n, distinct values))
- **Most Important Observation:** When only the nearest prior occurrence of something matters, a single hash map replaces an entire windowed rescan
- **Interview Difficulty:** Easy
- **One-line memory trick:** Remember only the last place you saw it

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return true if there are two distinct indices i and j in the array such that nums[i] == nums[j] and abs(i - j) <= k. Otherwise, return false.

In other words, check whether some value appears twice within a window of at most k positions. Equal values that are farther apart than k do not count.

Notes:
- If k is 0, no pair of distinct indices can satisfy abs(i - j) <= 0, so the answer is false.
- Only one qualifying pair is needed for true.

Input format: the first line contains two integers n and k. The second line contains the n integers of nums separated by spaces.

Output format: print true if such a pair of indices exists, otherwise print false.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,1], k = 3
Output: true
```

nums[0] == nums[3] == 1 and abs(0 - 3) = 3 <= 3.
**Example 2**

```
Input:  nums = [1,0,1,1], k = 1
Output: true
```

nums[2] == nums[3] == 1 and abs(2 - 3) = 1 <= 1.
**Example 3**

```
Input:  nums = [1,2,3,1,2,3], k = 2
Output: false
```

Every value repeats exactly 3 positions later, for example nums[0] and nums[3], and 3 is larger than k = 2.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^9 <= nums[i] <= 10^9`
- `0 <= k <= 10^5`

## Hints

<details><summary>Hint 1</summary>

You don't need to compare every pair of equal values; only the distance to the MOST RECENT occurrence of a value ever matters, since it's the closest possible match.

</details>

<details><summary>Hint 2</summary>

Keep a hash map from value to the index it was last seen at, updated as you scan through the array once.

</details>

<details><summary>Hint 3</summary>

Before updating a value's last-seen index, check whether it was already seen, and if so, whether the distance to that previous occurrence is within k.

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
    // Print "true" if two equal values exist within index distance k of each
    // other, otherwise print "false".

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
        // Print "true" if two equal values exist within index distance k of each
        // other, otherwise print "false".
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" if two equal values exist within index distance k of each
    # other, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" if two equal values exist within index distance k of each
// other, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
4 3
1 2 3 1
```

Expected output:

```
true
```
**Test 2**

Input:

```
4 1
1 0 1 1
```

Expected output:

```
true
```
**Test 3**

Input:

```
6 2
1 2 3 1 2 3
```

Expected output:

```
false
```

