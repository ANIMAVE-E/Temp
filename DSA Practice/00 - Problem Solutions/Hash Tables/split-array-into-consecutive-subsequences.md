# Split Array into Consecutive Subsequences

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: hash-table, greedy · Category: Hash Tables

> Brute force to optimized: greedy extension with two hash maps tracking remaining counts and subsequence ends.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/split-array-into-consecutive-subsequences  
Code editor: https://algorithmxlr8.io/solve-dsa/split-array-into-consecutive-subsequences

## 1. Problem Statement

Given an integer array **nums** sorted in non decreasing order, determine whether it can be split into one or more subsequences, where each subsequence consists of consecutive integers and has a length of at least 3.

![](../images/split-array-into-consecutive-subsequences/1784886137742-344119422.png)

*Greedily extend an existing run whenever possible, otherwise start a fresh run of 3*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array sorted in non-decreasing order |
| Output | true if nums can be split into one or more subsequences of consecutive integers, each of length at least 3 |
| Goal | Determine this efficiently, ideally in a single linear pass with O(1) average work per element |
| Constraints | 1 <= nums.length <= 10000, -1000 <= nums[i] <= 1000, nums is sorted in non-decreasing order |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Decide, for each number, whether it extends something or starts something new | A greedy choice with an exchange-argument justification: prefer extending |
| Need to know how many subsequences currently end at a given value | A hash map from value to count of subsequences ending there, updated incrementally |
| Need to know how many of a value remain unplaced | A hash map of remaining counts, decremented as values are consumed |

---

## 3. Understand the Problem

Given an integer array **nums** sorted in non decreasing order, determine whether it can be split into one or more subsequences, where each subsequence consists of consecutive integers and has a length of at least 3.

> **Analogy: Dealing a Sorted Hand of Cards Into Valid Straights**
> 
> Like dealing a sorted hand of numbered cards into separate straights, where every straight must contain at least 3 consecutive numbers, deciding for each card whether it extends an existing straight or starts a brand new one.

![](../images/split-array-into-consecutive-subsequences/1784728659155-719225894.png)

*Split the sorted array into groups of consecutive numbers, each group at least length 3*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 3, 4, 5]

| Step | Result | Why |
|---|---|---|
| Split into [1, 2, 3] and [3, 4, 5] | both are consecutive runs of length 3 | Every number in nums is used exactly once across the two groups, and each group is both consecutive and at least length 3 |
| Answer | true | A valid split exists that satisfies both requirements for every group |

### Example: nums = [1, 2, 3, 3, 4, 4, 5, 5]

| Step | Result | Why |
|---|---|---|
| Split into [1, 2, 3, 4, 5] and [3, 4, 5] | both are valid consecutive runs of length at least 3 | The first group uses one copy each of 1 through 5, and the second group uses the remaining duplicate copies of 3, 4, and 5 |
| Answer | true | Every number, including both duplicates, is accounted for in a valid group |

### Edge case: nums = [1, 2, 3, 4, 4, 5]

No valid split exists here that gives every group a length of at least 3 (one attempted split leaves a leftover group of length 2), so the answer is **false**.

---

## 5. How Should We Think?

Before writing any code, notice that scanning nums in order and deciding, for each number, "does this extend something already started, or do I need to start something new" is a natural greedy structure, and greedy structures need a reason why the greedy choice can never backfire.

> 💡 **Building the Intuition**
> 
> Observation 1: Since nums is sorted, when a number is reached, every subsequence that could ever be extended by it must already exist and must end exactly one less than it, so checking "does anything currently end at value minus 1" is the complete extension check.  
>   
> Observation 2: If nothing can be extended, the only other option is starting a brand new subsequence, which requires this value and the next two consecutive values to still be available.  
>   
> Observation 3: Between these two options, extending an existing subsequence is always at least as good as starting a new one: a subsequence that is already valid, length 3 or more, only gets more flexible by growing longer, since a longer valid group is still valid, while a number not used to extend might be needed later to complete some other group's minimum length of 3.  
>   
> Observation 4: Because this preference is always safe, the decision at every number becomes purely mechanical: check one hash map for an extendable ending, and if that fails, check another hash map of remaining counts for the two following values, no backtracking or reconsideration ever needed.  
>   
> Whenever a greedy choice can be shown to never make later choices worse, an exchange argument where swapping a "new start" for an "extension" never hurts, commit to it fully and implement it with direct O(1) lookups instead of any search or backtracking.

The real subtlety in this problem is not speeding anything up further, both approaches already run in O(n), it is correctly justifying why greedily preferring extension over starting fresh is always safe, and then implementing that justified rule cleanly with exactly two hash maps.

---

## 6. Brute Force Solution

Maintain counts of how many times each value still needs to be placed, and for each value in order, scan for an existing valid subsequence it could be appended to by checking, from scratch, how many subsequences currently end at the value just before it.

### Step by step algorithm

- Count the remaining occurrences of every value.
- For each number, scan to see whether a subsequence ending at the previous value can be extended.
- If not, check whether a brand new subsequence of length 3 can be started using this value and the next two.
- If neither is possible, the array cannot be split validly.

**python**

```python
def is_possible(nums):
    from collections import Counter
    count = Counter(nums)
    ends = Counter()                                          # how many subsequences currently end at each value

    for num in nums:
        if count[num] == 0:
            continue                                                # already placed
        count[num] -= 1
        appended = False
        for candidate_end in [num - 1]:                              # scan for an appendable subsequence
            if ends[candidate_end] > 0:
                ends[candidate_end] -= 1
                ends[num] += 1
                appended = True
        if not appended:
            if count[num + 1] > 0 and count[num + 2] > 0:
                count[num + 1] -= 1
                count[num + 2] -= 1
                ends[num + 2] += 1
            else:
                return False
    return True


if __name__ == "__main__":
    print(is_possible([1, 2, 3, 3, 4, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isPossible(int[] nums) {
        Map<Integer, Integer> count = new HashMap<>();
        for (int num : nums) count.put(num, count.getOrDefault(num, 0) + 1);
        Map<Integer, Integer> ends = new HashMap<>();                   // how many subsequences currently end at each value

        for (int num : nums) {
            if (count.get(num) == 0) continue;
            count.put(num, count.get(num) - 1);
            boolean appended = false;
            if (ends.getOrDefault(num - 1, 0) > 0) {                        // check for an appendable subsequence
                ends.put(num - 1, ends.get(num - 1) - 1);
                ends.put(num, ends.getOrDefault(num, 0) + 1);
                appended = true;
            }
            if (!appended) {
                if (count.getOrDefault(num + 1, 0) > 0 && count.getOrDefault(num + 2, 0) > 0) {
                    count.put(num + 1, count.get(num + 1) - 1);
                    count.put(num + 2, count.get(num + 2) - 1);
                    ends.put(num + 2, ends.getOrDefault(num + 2, 0) + 1);
                } else {
                    return false;
                }
            }
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.isPossible(new int[]{1, 2, 3, 3, 4, 5}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPossible(vector<int>& nums) {
    unordered_map<int, int> count, ends;                                 // ends: how many subsequences end at each value
    for (int num : nums) count[num]++;

    for (int num : nums) {
        if (count[num] == 0) continue;
        count[num]--;
        bool appended = false;
        if (ends[num - 1] > 0) {                                             // check for an appendable subsequence
            ends[num - 1]--;
            ends[num]++;
            appended = true;
        }
        if (!appended) {
            if (count[num + 1] > 0 && count[num + 2] > 0) {
                count[num + 1]--;
                count[num + 2]--;
                ends[num + 2]++;
            } else {
                return false;
            }
        }
    }
    return true;
}

int main() {
    vector<int> nums = {1, 2, 3, 3, 4, 5};
    cout << (isPossible(nums) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- Skipping when a value's remaining count is 0 avoids reconsidering any value that has already been fully consumed by earlier decisions, since every occurrence of a number is placed into exactly one subsequence, never reused.
- The extension check is written as a loop over a single-element list, functionally identical to a direct if check, but structured this way to make the extension attempt read as one explicit, isolated step before falling through to the new-subsequence attempt.
- The new-subsequence check tests availability of both the next value and the one after it together, since starting a valid length-3 run needs both of the next two consecutive values to still be available, not just one.

---

## 7. Analyze the Brute Force

Every number is either appended to an existing valid subsequence or used to start a fresh length 3 subsequence, correctly greedy since always preferring to extend an existing subsequence never hurts, a longer subsequence is still valid.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass, since each map lookup is O(1) on average.  
> **Space:** O(n), for the count and ends maps.

**Limitation:** this greedy approach is actually already close to optimal in complexity, the real refinement is stating precisely why the "always prefer extending" greedy rule is provably correct rather than just applying it.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Unusually for a "brute force to optimized" progression, both versions here already run in O(n) time using the exact same two hash maps, since the correct greedy rule was already being applied. What actually changes is not complexity but clarity and confidence: the earlier version wraps the extension check inside a single-element loop and an "appended" flag, structure that obscures the fact that this is really just one direct condition. Stripping that down to a plain if, else-if, else directly mirrors the three logical outcomes for any number: extend, start fresh, or fail, making the greedy exchange argument, and the code implementing it, easy to state and verify together. This is a case where "optimizing" means simplifying the implementation to directly match the proven-correct logic, not reducing asymptotic cost, since there was no further cost left to remove.

The greedy rule works because ending a subsequence exactly where it is never creates a problem: any subsequence of length 3 or more is already valid, and choosing to extend it further only ever helps place more numbers, never hurts. Formalizing this into the two hash maps, remaining counts, and subsequences currently ending at each value, makes every decision an O(1) lookup, which is exactly what the approach above already does. The remaining optimization is purely about implementation clarity: using two clean maps built once, rather than any redundant rescanning.

---

## 9. Optimized Solution

The same two hash map approach, with clean state: remaining counts and subsequences currently ending at each value.

### Dry run for nums = [1, 2, 3, 3, 4, 5]

| Number | Action | Why |
|---|---|---|
| 1 | no subsequence ends at 0, start a new one using 1, 2, 3 | 0 has never been recorded as an ending value, so 1 cannot extend anything and must instead anchor a fresh length-3 group with 2 and 3 |
| 2 | already used as part of starting the subsequence above | 2 was consumed the moment the new subsequence [1, 2, 3] was formed, so it is not independently reconsidered |
| 3 (first occurrence) | already used as part of starting the subsequence above | This copy of 3 was also consumed as the third element of [1, 2, 3] |
| 3 (second occurrence) | no subsequence ends at 2 (already consumed), start a new one using 3, 4, 5 | The only subsequence ending at 2 was already used up forming [1, 2, 3], so this second 3 must anchor its own new group with 4 and 5 |
| 4 | already used as part of starting the second subsequence | This 4 was consumed as the second element of the newly started [3, 4, 5] group |
| 5 | already used as part of starting the second subsequence | This 5 was consumed as the third element of [3, 4, 5], completing both groups successfully |

![](../images/split-array-into-consecutive-subsequences/1784728661095-599837450.png)

*Optimized: greedily extend an existing run ending one less, or start a fresh run of 3*

**python**

```python
def is_possible(nums):
    count = {}
    for num in nums:
        count[num] = count.get(num, 0) + 1
    ends = {}                                                 # subsequences currently ending at each value

    for num in nums:
        if count[num] == 0:
            continue
        count[num] -= 1
        if ends.get(num - 1, 0) > 0:
            ends[num - 1] -= 1
            ends[num] = ends.get(num, 0) + 1                      # extend an existing subsequence
        elif count.get(num + 1, 0) > 0 and count.get(num + 2, 0) > 0:
            count[num + 1] -= 1
            count[num + 2] -= 1
            ends[num + 2] = ends.get(num + 2, 0) + 1                # start a brand new subsequence of length 3
        else:
            return False
    return True


if __name__ == "__main__":
    print(is_possible([1, 2, 3, 3, 4, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isPossible(int[] nums) {
        Map<Integer, Integer> count = new HashMap<>();
        for (int num : nums) count.merge(num, 1, Integer::sum);
        Map<Integer, Integer> ends = new HashMap<>();                    // subsequences currently ending at each value

        for (int num : nums) {
            if (count.get(num) == 0) continue;
            count.merge(num, -1, Integer::sum);
            if (ends.getOrDefault(num - 1, 0) > 0) {
                ends.merge(num - 1, -1, Integer::sum);
                ends.merge(num, 1, Integer::sum);                            // extend an existing subsequence
            } else if (count.getOrDefault(num + 1, 0) > 0 && count.getOrDefault(num + 2, 0) > 0) {
                count.merge(num + 1, -1, Integer::sum);
                count.merge(num + 2, -1, Integer::sum);
                ends.merge(num + 2, 1, Integer::sum);                          // start a brand new subsequence of length 3
            } else {
                return false;
            }
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.isPossible(new int[]{1, 2, 3, 3, 4, 5}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPossible(vector<int>& nums) {
    unordered_map<int, int> count, ends;                                  // ends: subsequences currently ending at each value
    for (int num : nums) count[num]++;

    for (int num : nums) {
        if (count[num] == 0) continue;
        count[num]--;
        if (ends[num - 1] > 0) {
            ends[num - 1]--;
            ends[num]++;                                                     // extend an existing subsequence
        } else if (count[num + 1] > 0 && count[num + 2] > 0) {
            count[num + 1]--;
            count[num + 2]--;
            ends[num + 2]++;                                                   // start a brand new subsequence of length 3
        } else {
            return false;
        }
    }
    return true;
}

int main() {
    vector<int> nums = {1, 2, 3, 3, 4, 5};
    cout << (isPossible(nums) ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with O(1) average map operations.  
> **Space:** O(n), for the two hash maps.

### Why This Works

ends[v] correctly tracks how many subsequences currently have v as their most recent, largest, element, so checking ends at num minus 1 answers exactly the right question: does some subsequence exist that this specific number would extend? Because the greedy preference for extension over starting fresh is provably safe, an already-valid subsequence only becomes more flexible by growing, never less, always taking the extension path when available, and only falling back to starting fresh when it is not, is guaranteed to find a valid split whenever one exists.

| Situation for the current number | Action taken |
|---|---|
| A subsequence already ends at num minus 1 | Extend it: move the ending marker from num minus 1 to num |
| No subsequence ends at num minus 1, but num plus 1 and num plus 2 are both still available | Start a brand new subsequence using num, num plus 1, and num plus 2 |
| Neither option is possible | No valid split exists; return false immediately |

### Code walkthrough

- count is built once, in a single pass, before any placement decisions begin, so every lookup against it reflects the true remaining supply of each value at that point in the scan.
- Skipping a number whose remaining count is already 0 handles duplicate values correctly, since a number that has already been fully placed by an earlier decision should not trigger a second, redundant decision.
- The extension branch decrements the count of subsequences ending at num minus 1 and increments the count ending at num together, correctly modeling that the same subsequence has simply grown by one, not that a new one was created.
- The new-subsequence branch consumes the next two values from count immediately, ensuring they cannot be mistakenly reused as the start of some other subsequence later in the scan.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (extension check via a single-element loop) | O(n) | O(n) | Same underlying greedy technique as the optimized version, just with more indirection in how the extension check is expressed |
| Optimized (direct if / else-if / else greedy check) | O(n) | O(n) | Identical asymptotic cost; the improvement here is implementation clarity that directly mirrors the proven greedy rule |

---

## 11. Key Takeaways

The greedy "always prefer extending an existing subsequence over starting a new one" rule is provably safe here because a longer valid subsequence never becomes a problem later, only ever helps, which is the exchange argument that justifies the greedy choice.

### Common mistakes

- Preferring to start a new subsequence over extending an existing one, which can leave a shorter, invalid group behind that could have been avoided, since a number spent on a fresh start might have been the only thing keeping some other group above length 3.
- Forgetting to decrement the remaining count for a number when it gets consumed, causing it to be considered available again later and potentially double-counted into two different subsequences.
- Checking availability of only one of the next two values instead of requiring both, which could start an invalid "subsequence" that is actually missing one of its required consecutive members.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| An array shorter than 3 elements | Can never be split validly and should return false immediately, since no group of length at least 3 can ever be formed |
| An array that is one single run of consecutive numbers of length exactly 3 | The minimum valid case, correctly returning true since one full group is formed with nothing left over |

### Interview tips

- State the greedy exchange argument explicitly: extending an existing subsequence can never be worse than starting a new one, since any number that could complete a new length-3 group could equally well extend an already-valid longer group.

> **If The Interviewer Says This, Think This**
> 
> "Greedily decide to extend an existing group or start a new one" points toward asking whether an exchange argument justifies always preferring extension, and if so, implementing the decision as two direct hash map checks, not a search or backtracking.

### Interview Follow-up Questions

- How would you prove the greedy exchange argument rigorously, not just intuitively? Assume an optimal solution starts a new subsequence with a number that could have extended an existing one instead; swapping that choice never decreases any group's length and never breaks any other group, so an equally valid solution using the greedy rule always exists.
- What if the minimum required subsequence length were something other than 3? The same two-hash-map technique still applies, but the "start a new subsequence" branch must check for that many consecutive available values instead of exactly 2 more.
- How would you also reconstruct and return the actual subsequences, not just whether a valid split exists? Track each subsequence's members explicitly, for example as a list keyed by its current ending value, instead of only counting how many end at each value.

### Pattern Connections

- Same greedy-with-exchange-argument structure as interval scheduling and other "always prefer the locally safest choice" greedy algorithms.
- Same "two hash maps: what remains, and what state currently exists" bookkeeping style as Maximum Frequency Stack's frequency and group-stack maps.
- Same "sorted input enables a single forward greedy pass" insight as many array problems where sorting first turns a search into a direct scan.

> **Complexity Summary**
> 
> Brute force and optimized converge to the same technique here: O(n) time, O(n) space, using two hash maps tracking remaining counts and subsequence ends.

---

## 12. Final Summary

- **Pattern:** Greedy extension-preferred grouping into consecutive runs, backed by two hash maps
- **Core Idea:** Always prefer extending an existing valid subsequence over starting a new one, since a longer valid group only ever helps and never hurts later placements
- **Time:** O(n)
- **Space:** O(n), for the remaining-count and subsequence-ending hash maps
- **Most Important Observation:** A greedy rule is only trustworthy once an exchange argument proves it can never make a later outcome worse; here, extending over starting fresh is exactly such a safe rule
- **Interview Difficulty:** Hard
- **One-line memory trick:** Always extend if you can; only start fresh when you truly must

---

# Practice in the code editor

## Problem

You are given an integer array nums that is sorted in non-decreasing order.

Determine if it is possible to split nums into one or more subsequences such that both of the following conditions are true:
- Each subsequence is a consecutive increasing sequence, that is, each integer is exactly one more than the previous integer.
- All subsequences have a length of 3 or more.

Every element of nums must be placed in exactly one subsequence. Return true if you can split nums according to the above conditions, or false otherwise.

A subsequence of an array is a new array formed from the original array by deleting some (possibly none) of the elements without disturbing the relative positions of the remaining elements. For example, [1,3,5] is a subsequence of [1,2,3,4,5] while [1,3,2] is not. Equal values are different elements, so a value that appears twice must be used in two different subsequences.

Input format: The first line contains the integer n, the length of nums. The second line contains the n integers of nums in non-decreasing order, separated by spaces.

Output format: Print true if such a split exists, otherwise print false.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,3,4,5]
Output: true
```

nums can be split into the subsequences 1, 2, 3 and 3, 4, 5. Both are consecutive and both have length 3.
**Example 2**

```
Input:  nums = [1,2,3,3,4,4,5,5]
Output: true
```

nums can be split into 1, 2, 3, 4, 5 and 3, 4, 5. Every element is used exactly once and both parts have length at least 3.
**Example 3**

```
Input:  nums = [1,2,3,4,4,5]
Output: false
```

The two 4s must go into different subsequences. Whatever you do, one of them ends up in a sequence such as 4, 5 or just 4 that cannot reach length 3, so no valid split exists.

## Constraints

- `1 <= nums.length <= 10^4`
- `-1000 <= nums[i] <= 1000`
- `nums is sorted in non-decreasing order`

## Hints

<details><summary>Hint 1</summary>

Count how many times each value appears in nums.

</details>

<details><summary>Hint 2</summary>

Greedily process values left to right: for each occurrence of a value, first try to append it to an already-existing subsequence that currently ends at (value - 1), since extending an existing run is always at least as good as starting a new one.

</details>

<details><summary>Hint 3</summary>

Only if no such extendable subsequence exists should you try to start a brand new subsequence, which requires that (value + 1) and (value + 2) are both still available; if neither option works, the split is impossible.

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
    // Print "true" if nums (already sorted non-decreasing) can be split into
    // one or more subsequences of consecutive integers, each of length at
    // least 3, otherwise print "false".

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
        // Print "true" if nums (already sorted non-decreasing) can be split into
        // one or more subsequences of consecutive integers, each of length at
        // least 3, otherwise print "false".
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" if nums (already sorted non-decreasing) can be split into
    # one or more subsequences of consecutive integers, each of length at
    # least 3, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" if nums (already sorted non-decreasing) can be split into
// one or more subsequences of consecutive integers, each of length at
// least 3, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
6
1 2 3 3 4 5
```

Expected output:

```
true
```
**Test 2**

Input:

```
8
1 2 3 3 4 4 5 5
```

Expected output:

```
true
```
**Test 3**

Input:

```
6
1 2 3 4 4 5
```

Expected output:

```
false
```

