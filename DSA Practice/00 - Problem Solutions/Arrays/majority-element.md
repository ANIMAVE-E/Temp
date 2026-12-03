# Majority Element

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: arrays, hash-table · Category: Arrays

> Brute force to optimized: counting every candidate versus a frequency map versus Boyer-Moore voting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/majority-element  
Code editor: https://algorithmxlr8.io/solve-dsa/majority-element

## 1. Problem Statement

**Problem Summary:** Given an array nums of size n, return the majority element, the value that appears more than n divided by 2 times. It is guaranteed that a majority element always exists in the array.

![](../images/majority-element/1784797781236-428381119.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given nums, return the single value guaranteed to appear more than n divided by 2 times. |
| Input | nums, an array of integers of size n. |
| Output | A single integer, the majority element. |
| Constraints | 1 <= nums.length <= 50000, a majority element is always guaranteed to exist. |
| Requirements | This is a pure computation with a single numeric answer, there is no array to mutate; the guarantee that a true majority exists is itself part of what the fastest solution relies on. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Frequency counting, further reduced to the Boyer-Moore voting trick, a cancellation game that exploits the guarantee that a true majority exists. |
| Difficulty | Beginner |
| Tags | Arrays, Hash Table |
| Interview Focus | Recognizing that the guaranteed-majority constraint is not just a convenience, it is what makes a simple running candidate and count sufficient, with no frequency map needed at all. |

---

## 3. Understand the Problem

Given an array **nums** of size n, return the majority element, the value that appears more than n divided by 2 times. It is guaranteed that a majority element always exists in the array.

> **Analogy: A Landslide Election Result**
> 
> Like counting votes where one candidate is guaranteed to have won more than half of all votes cast. Even without a full formal tally, tracking a single leading candidate and a running lead count is enough to identify the winner.

![](../images/majority-element/1784663862191-713100672.png)

*One value appears in more than half of the array*

---

## 4. Understand with Examples

### Example: nums = [3, 2, 3]

| Step | Result |
|---|---|
| n equals 3, majority needs more than 1.5 occurrences | so at least 2 |
| 3 appears twice, 2 appears once | 3 is the majority |
| Answer | 3 |

### Example: nums = [2, 2, 1, 1, 1, 2, 2]

| Step | Result |
|---|---|
| n equals 7, majority needs more than 3.5 occurrences | so at least 4 |
| 2 appears four times, 1 appears three times | 2 is the majority |
| Answer | 2 |

### Edge case: nums = [1]

With a single element, that element trivially appears more than half the time, so the answer is **1**.

---

## 5. How Should We Think?

It is worth asking what the "a majority element is guaranteed to exist" constraint actually buys beyond just simplifying the problem statement.

> 💡 **How Should We Think?**
> 
> Observation 1: Counting each distinct value exactly once, with a hash map, already removes the brute force's repeated recounting, the same frequency counting idea used elsewhere in this sheet.  
>   
> Observation 2: This problem carries a stronger guarantee than most: the majority element does not just appear most often, it appears more than every other value COMBINED, since it exceeds n divided by 2.  
>   
> Observation 3: That guarantee turns the array into a cancellation game, if every occurrence of the majority element is paired off against a different value and both cancel, there still cannot be enough non-majority values left to cancel every majority occurrence.  
>   
> Observation 4: Testing nums equal to [2, 2, 1, 1, 1, 2, 2] confirms it, even though the running candidate briefly switches to 1 partway through, the true majority value 2 always ends up the one left standing once every value has taken its turn either adding to or cancelling the running count.

Recognizing that "more than half" specifically means "outnumbers everything else combined" is what unlocks the cancellation trick, rather than treating the guarantee as just a convenience that avoids an edge case.

---

## 6. Brute Force Solution

For every distinct value in the array, count how many times it occurs by scanning the whole array, and return the value whose count exceeds half the array length.

### Step by step algorithm

- For every index i, treat nums[i] as a candidate.
- Count how many times this candidate appears across the whole array.
- If that count is more than n divided by 2, return the candidate.

**python**

```python
def majority_element(nums):
    n = len(nums)
    for i in range(n):                                      # try every element as a candidate
        candidate = nums[i]
        count = 0
        for num in nums:                                       # count how often it actually appears
            if num == candidate:
                count += 1
        if count > n // 2:
            return candidate
    return -1


if __name__ == "__main__":
    nums = [2, 2, 1, 1, 1, 2, 2]
    print(majority_element(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int majorityElement(int[] nums) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {                             // try every element as a candidate
            int candidate = nums[i];
            int count = 0;
            for (int num : nums) {                                    // count how often it actually appears
                if (num == candidate) count++;
            }
            if (count > n / 2) return candidate;
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] nums = {2, 2, 1, 1, 1, 2, 2};
        Main solution = new Main();
        System.out.println(solution.majorityElement(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int majorityElement(vector<int>& nums) {
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {                              // try every element as a candidate
        int candidate = nums[i];
        int count = 0;
        for (int num : nums) {                                     // count how often it actually appears
            if (num == candidate) count++;
        }
        if (count > n / 2) return candidate;
    }
    return -1;
}

int main() {
    vector<int> nums = {2, 2, 1, 1, 1, 2, 2};
    cout << majorityElement(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- Every index is tried as a candidate, even though many indices share the same value and end up recomputing an identical count.
- Each candidate's count is computed by scanning the entire array from scratch, with no memory carried over between candidates.
- The function returns as soon as a count exceeds n divided by 2, relying on the guarantee that exactly one such value exists.

---

## 7. Analyze the Brute Force

Since a majority element is guaranteed to exist, checking every candidate's true count will always find it.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), a full rescan for every candidate.  
> **Space:** O(1), no extra data structure is used.

**Limitation:** the same counts get recomputed repeatedly whenever a value repeats as a candidate, instead of being counted just once per distinct value.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why recomputing every candidate's count works but is wasteful: a value that repeats many times as a candidate has its full count recomputed from scratch every single time it appears.  
>   
> What a hash map fixes directly: tallying every value's frequency in a single pass, so each distinct value is counted exactly once instead of once per occurrence.  
>   
> Can the counting be avoided entirely: yes, but only because of the specific "more than half" guarantee this problem provides, which is stronger than a typical frequency question.  
>   
> What does that guarantee actually unlock: a cancellation game, where a running candidate and count can track the majority value without ever recording a full frequency table.  
>   
> The core idea: build a frequency map first as the general purpose fix, then recognize the guaranteed-majority constraint allows an even leaner running candidate and count instead.

Count every value exactly once using a hash map from value to frequency, built in a single pass. Once every count is known, the value whose count exceeds half the array length is the majority element.

---

## 9. Optimized Solution

Build a frequency map in one pass, then scan it for the value exceeding half the array length.

### Dry run for nums = [2, 2, 1, 1, 1, 2, 2]

| Value | Final count |
|---|---|
| 2 | 4 |
| 1 | 3 |

![](../images/majority-element/1784663863761-509169910.png)

*Optimized: count every value once, then find the one exceeding half the array length*

**python**

```python
def majority_element(nums):
    counts = {}
    for num in nums:
        counts[num] = counts.get(num, 0) + 1                    # tally how many times each value appears
    n = len(nums)
    for value, count in counts.items():
        if count > n // 2:
            return value
    return -1


if __name__ == "__main__":
    nums = [2, 2, 1, 1, 1, 2, 2]
    print(majority_element(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int majorityElement(int[] nums) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int num : nums) {
            counts.put(num, counts.getOrDefault(num, 0) + 1);         // tally how many times each value appears
        }
        int n = nums.length;
        for (Map.Entry<Integer, Integer> entry : counts.entrySet()) {
            if (entry.getValue() > n / 2) return entry.getKey();
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] nums = {2, 2, 1, 1, 1, 2, 2};
        Main solution = new Main();
        System.out.println(solution.majorityElement(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int majorityElement(vector<int>& nums) {
    unordered_map<int, int> counts;
    for (int num : nums) {
        counts[num]++;                                              // tally how many times each value appears
    }
    int n = (int)nums.size();
    for (auto& entry : counts) {
        if (entry.second > n / 2) return entry.first;
    }
    return -1;
}

int main() {
    vector<int> nums = {2, 2, 1, 1, 1, 2, 2};
    cout << majorityElement(nums) << endl;
    return 0;
}
```

### Why This Works

This works because the frequency map accumulates the exact true count of every distinct value across a single pass, and since a majority element is guaranteed to exist, scanning the finished map for the one count exceeding n divided by 2 is guaranteed to find it.

| Case | What Happens | Result |
|---|---|---|
| A value is encountered during the counting pass | Its entry in the map is incremented by one | The map ends up holding the exact true frequency of every distinct value |
| The map is scanned afterward | The one entry whose count exceeds n divided by 2 is returned | The guaranteed majority element is identified directly |

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to count, one pass over the distinct values.  
> **Space:** O(n), for the frequency map in the worst case.

---

## 10. Further Optimization: Boyer-Moore Voting

Because the majority element is guaranteed to occur more than n divided by 2 times, it can outlast every other value in a simple cancellation game: keep one running candidate and a count. On each new value, if the count is 0, adopt this value as the new candidate. If the value matches the candidate, increment the count, otherwise decrement it. Every non majority value can cancel out at most as many majority votes as its own occurrences allow, so the majority element is guaranteed to be the candidate left standing at the end.

### Dry run for nums = [2, 2, 1, 1, 1, 2, 2]

| Value | Candidate before | Count before | Action | Candidate after | Count after |
|---|---|---|---|---|---|
| 2 | none | 0 | count is 0, adopt 2 | 2 | 1 |
| 2 | 2 | 1 | matches candidate | 2 | 2 |
| 1 | 2 | 2 | mismatch, decrement | 2 | 1 |
| 1 | 2 | 1 | mismatch, decrement | 2 | 0 |
| 1 | 2 | 0 | count is 0, adopt 1 | 1 | 1 |
| 2 | 1 | 1 | mismatch, decrement | 1 | 0 |
| 2 | 1 | 0 | count is 0, adopt 2 | 2 | 1 |

![](../images/majority-element/1784663865382-111198206.png)

*Further optimization: a single running candidate survives every cancellation*

**python**

```python
def majority_element(nums):
    candidate = None
    count = 0
    for num in nums:
        if count == 0:
            candidate = num                                       # no votes left, adopt a new candidate
        count += 1 if num == candidate else -1                     # matching vote adds, mismatch cancels
    return candidate


if __name__ == "__main__":
    nums = [2, 2, 1, 1, 1, 2, 2]
    print(majority_element(nums))
```

**java**

```java
public class Main {
    int majorityElement(int[] nums) {
        Integer candidate = null;
        int count = 0;
        for (int num : nums) {
            if (count == 0) {
                candidate = num;                                        // no votes left, adopt a new candidate
            }
            count += (num == candidate) ? 1 : -1;                        // matching vote adds, mismatch cancels
        }
        return candidate;
    }

    public static void main(String[] args) {
        int[] nums = {2, 2, 1, 1, 1, 2, 2};
        Main solution = new Main();
        System.out.println(solution.majorityElement(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int majorityElement(vector<int>& nums) {
    int candidate = 0;
    int count = 0;
    for (int num : nums) {
        if (count == 0) {
            candidate = num;                                          // no votes left, adopt a new candidate
        }
        count += (num == candidate) ? 1 : -1;                          // matching vote adds, mismatch cancels
    }
    return candidate;
}

int main() {
    vector<int> nums = {2, 2, 1, 1, 1, 2, 2};
    cout << majorityElement(nums) << endl;
    return 0;
}
```

### Code walkthrough

- Whenever the running count reaches 0, the current value is adopted as the new candidate, restarting the cancellation game from that point onward.
- Every value that matches the current candidate increments the count, while every mismatch decrements it, exactly mirroring votes cast for versus against the current candidate.
- Since the true majority element occurs more than every other value combined, it is mathematically guaranteed to survive as the final candidate, regardless of how the count rises and falls along the way.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant work per element.  
> **Space:** O(1), only the candidate and count are kept, no frequency map needed.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (recount every candidate) | O(n squared) | O(1) | Not applicable, a single numeric answer with no ordering requirement | Correct, but repeats identical counts for every repeated candidate value. |
| Optimized (frequency map) | O(n) | O(n), for the map | Not applicable, a single numeric answer with no ordering requirement | A solid, general purpose answer, works even without the majority guarantee. |
| Further optimized (Boyer-Moore voting) | O(n) | O(1) | Not applicable, a single numeric answer with no ordering requirement | The strongest answer, but specifically relies on a true majority being guaranteed to exist. |

---

## 12. Key Takeaways

This problem's further round, Boyer-Moore voting, is a specific trick that only works because a true majority element is guaranteed to exist. Without that guarantee, the algorithm would still return some value, but it would need a second pass to verify that value actually occurs more than half the time.

### Common Mistakes

- Applying Boyer-Moore voting when a majority element is not guaranteed to exist, without adding a verification pass afterward.
- Forgetting to handle the very first element, where the count starts at 0 and a candidate must be adopted immediately.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single element array | Trivially its own majority element. |
| The majority element appearing in a solid consecutive block versus scattered throughout | Both are handled identically by Boyer-Moore voting. |

### Interview Tips

Explain the cancellation intuition in plain language first (every non majority vote can cancel at most one majority vote, but there simply are not enough non majority votes to cancel them all) before writing the two variable implementation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this without extra space"**, think: Boyer-Moore voting, a running candidate and count, relying on the guaranteed majority.  
> If the interviewer says **"what if a majority is not guaranteed"**, think: Boyer-Moore voting still finds a candidate, but a second verification pass is now required.  
> If the interviewer says **"why does the cancellation trick actually work"**, think: the majority element outnumbers every other value combined, so it can never be fully cancelled away.

### Interview Follow-up Questions

- Why does the "more than n divided by 2" guarantee specifically make Boyer-Moore voting correct?
- How would you adapt this to find every element appearing more than n divided by 3 times, the Majority Element II variant?
- What extra step would you add if a majority element were not guaranteed to exist?
- How would you find the majority element if the array were streamed and could not be stored in memory all at once?
- How would this approach change if you needed the index of the majority element's first occurrence, not just its value?

### Pattern Connections

- Contains Duplicate and Missing Number, whose hash based counting and membership techniques are the more general purpose ancestor of this problem's frequency map step.
- Majority Element II, which extends the same voting idea to track two candidates at once for a lower threshold.
- Single Number, which uses a different constant space trick, XOR, to find a value defined by its own special count guarantee.
- Any streaming or single pass problem where a strong guarantee about the data (such as strictly more than half) unlocks a constant space trick beyond ordinary counting.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(n) space. Further optimized (Boyer-Moore voting): O(n) time, O(1) space.

---

## 13. Final Summary

- **Pattern:** frequency counting, further reduced to the Boyer-Moore voting trick, a cancellation game that exploits the guarantee that a true majority exists.
- **Core Idea:** since the majority element outnumbers every other value combined, a single running candidate and count, adopting a new candidate whenever the count hits zero, is guaranteed to converge on the true majority element.
- **Time:** O(n squared) for the brute force, O(n) for both optimized versions.
- **Space:** O(1) for the brute force, O(n) for the frequency map version, O(1) for Boyer-Moore voting.
- **Most Important Observation:** "more than half" is a much stronger guarantee than "most common", and that extra strength is exactly what makes a pure cancellation trick correct.
- **Interview Difficulty:** easy to write a correct frequency map version; deriving and explaining why Boyer-Moore voting is correct is what shows real depth.
- **One line memory trick:** adopt a new candidate when the count hits zero, add on a match, subtract on a mismatch.

---

# Practice in the code editor

## Problem

Given an array nums of size n, return the majority element.

The majority element is the element that appears more than floor(n / 2) times. You may assume that the majority element always exists in the array. Because it fills more than half of the positions, there can be only one such element, so the answer is unique.

Elements can be negative, and other values may also repeat, as long as none of them reaches the majority. For example, in [2,2,1,1,1,2,2] the value 1 appears three times but 2 appears four times out of seven, so 2 is the majority element.

Follow-up: Could you solve the problem in linear time and in O(1) space?

Input format: The first line contains the integer n. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the majority element.

## Examples

**Example 1**

```
Input:  nums = [3,2,3]
Output: 3
```

n = 3, so the majority element must appear more than 1 time. The value 3 appears 2 times.
**Example 2**

```
Input:  nums = [2,2,1,1,1,2,2]
Output: 2
```

n = 7, so the majority element must appear more than 3 times. The value 2 appears 4 times, while 1 appears only 3 times.
**Example 3**

```
Input:  nums = [5,5,5,5,1,2,3]
Output: 5
```

The value 5 appears 4 times out of 7, which is more than 3.

## Constraints

- `n == nums.length`
- `1 <= n <= 5 * 10^4`
- `-10^9 <= nums[i] <= 10^9`
- `A majority element always exists in nums`

## Hints

<details><summary>Hint 1</summary>

Counting occurrences of every distinct value with a hash map works, but there is a cleverer approach that needs no extra space at all.

</details>

<details><summary>Hint 2</summary>

Think of it as a cancellation game: pair up a candidate element with any different element, and they cancel each other out. Since the majority element appears more than half the time, it can never be fully cancelled out.

</details>

<details><summary>Hint 3</summary>

Keep a running candidate and a running count. Whenever the count drops to 0, adopt the current element as the new candidate; increment when the current element matches the candidate, decrement otherwise. The candidate left standing at the end is guaranteed to be the majority element.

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
    // Print the element that appears more than n / 2 times.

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
        // Print the element that appears more than n / 2 times.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the element that appears more than n / 2 times.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the element that appears more than n / 2 times.

```

## Sample test cases

**Test 1**

Input:

```
3
3 2 3
```

Expected output:

```
3
```
**Test 2**

Input:

```
7
2 2 1 1 1 2 2
```

Expected output:

```
2
```

