# First Missing Positive

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: arrays, hash-table · Category: Arrays

> Brute force to optimized: linear search per candidate versus a hash set versus in place index marking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/first-missing-positive  
Code editor: https://algorithmxlr8.io/solve-dsa/first-missing-positive

## 1. Problem Statement

**Problem Summary:** Given an unsorted array of integers nums, find the smallest missing positive integer, ideally in O(n) time using only O(1) extra space. The array may contain negatives, zeros, duplicates, and values far larger than the array's own length.

![](../images/first-missing-positive/1784798874182-214688110.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the smallest positive integer that does not appear anywhere in nums. |
| Input | nums, an array of n integers, possibly negative, zero, duplicated, or larger than n. |
| Output | A single positive integer, the smallest one missing from nums. |
| Constraints | 1 <= nums.length <= 300000, values can be any 32 bit integer. |
| Requirements | The ideal solution runs in O(n) time using only O(1) extra space, which rules out a hash set as the final answer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Hash set membership, further reduced to the "index as hash" trick, placing each in range value at its own index within the array itself. |
| Difficulty | Advanced |
| Tags | Arrays, Hash Table |
| Interview Focus | Recognizing that the answer is always bounded by n plus 1, which means the array itself has exactly enough slots to serve as its own lookup structure. |

---

## 3. Understand the Problem

Given an unsorted array of integers **nums**, find the smallest missing positive integer, ideally in O(n) time using only O(1) extra space. The array may contain negatives, zeros, duplicates, and values far larger than the array's own length.

> **Analogy: The First Empty Numbered Locker**
> 
> Imagine a row of numbered lockers starting from locker 1, and a pile of tickets with random numbers on them, some negative, some huge, some repeated. Placing every valid ticket into its own matching locker number reveals the first locker left empty.

![](../images/first-missing-positive/1784664479594-352725666.png)

*Find the smallest positive integer that never appears in the array*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 0]

| Step | Result | Why |
|---|---|---|
| 1 and 2 are present | 3 is the smallest positive missing | 0 is not positive, so it is irrelevant to the search |
| Answer | 3 | every positive integer smaller than 3 is already present |

### Example: nums = [3, 4, -1, 1]

| Step | Result | Why |
|---|---|---|
| 1 is present, but 2 is not | 2 is the smallest positive missing | negative and out of range values like -1, 3, and 4 do not block 2 from being the answer |
| Answer | 2 | every positive integer smaller than 2 is already present |

### Edge case: nums = [7, 8, 9, 11, 12]

None of the values 1, 2, or 3 appear anywhere in this array, so the smallest missing positive integer is simply **1**, regardless of how large the other values are.

---

## 5. How Should We Think?

It helps to ask exactly how large the answer could possibly be, since that bound is the key to the fastest solution.

> 💡 **How Should We Think?**
> 
> Observation 1: Contains Duplicate and Two Sum already showed that a hash set or hash map turns "does this value exist" into an O(1) average lookup, which is directly usable here, build a set of every present value, then scan candidates 1, 2, 3 upward.  
>   
> Observation 2: That hash set costs O(n) extra space. But with only n elements in the array, there can be at most n distinct positive integers present, so the answer can never exceed n plus 1, a much smaller bound than it might first appear.  
>   
> Observation 3: Since the answer is guaranteed to live within [1, n], the array's own n slots are already exactly the right size to act as a lookup table, if every value v within that range is placed at index v minus 1.  
>   
> Observation 4: Repeatedly swapping each in range value into its rightful index, then scanning once for the first index whose value does not match, correctly reveals the answer with no extra structure at all, confirmed by tracing nums equal to [3, 4, -1, 1] through to its correct answer, 2.

Recognizing that the answer is bounded by n plus 1 is what turns an O(n) extra space hash set into an in place O(1) extra space solution, by letting the array serve as its own hash structure.

---

## 6. Brute Force Solution

Starting from 1, check each candidate positive integer in turn to see whether it exists anywhere in the array, and return the first one that does not.

### Step by step algorithm

- Starting from candidate = 1, search the whole array for that candidate.
- If it is not found, return it as the answer.
- Otherwise move to the next candidate and repeat.

**python**

```python
def first_missing_positive(nums):
    candidate = 1
    while True:
        if candidate not in nums:                             # linear search through the whole array
            return candidate
        candidate += 1


if __name__ == "__main__":
    nums = [3, 4, -1, 1]
    print(first_missing_positive(nums))
```

**java**

```java
public class Main {
    int firstMissingPositive(int[] nums) {
        int candidate = 1;
        while (true) {
            boolean found = false;
            for (int num : nums) {                                    // linear search through the whole array
                if (num == candidate) { found = true; break; }
            }
            if (!found) return candidate;
            candidate++;
        }
    }

    public static void main(String[] args) {
        int[] nums = {3, 4, -1, 1};
        Main solution = new Main();
        System.out.println(solution.firstMissingPositive(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int firstMissingPositive(vector<int>& nums) {
    int candidate = 1;
    while (true) {
        bool found = false;
        for (int num : nums) {                                     // linear search through the whole array
            if (num == candidate) { found = true; break; }
        }
        if (!found) return candidate;
        candidate++;
    }
}

int main() {
    vector<int> nums = {3, 4, -1, 1};
    cout << firstMissingPositive(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- Candidates are tried in increasing order starting from 1, since the answer is defined as the smallest missing positive integer.
- Each candidate triggers a full linear search through the array, since no information from a previous candidate's search is reused.
- The loop is guaranteed to terminate, since there are only n values in the array, so at most n plus 1 candidates ever need to be checked.

---

## 7. Analyze the Brute Force

Since the answer is guaranteed to be at most n plus 1 (there are only n values in the array, so at most n distinct positive integers starting from 1 can be present), this eventually finds the correct candidate.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, a full linear search for up to n plus 1 candidates.  
> **Space:** O(1), no extra data structure is used.

**Limitation:** the array is rescanned from scratch for every single candidate, when a single pass could record everything that is actually present.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: every candidate triggers its own full rescan of the array, even though a single pass could record every present value just once.  
>   
> What a hash set fixes directly: recording every present value in one pass turns each candidate check into an O(1) average membership test instead of a full rescan.  
>   
> Can the hash set itself be avoided: yes, because the answer is bounded by n plus 1, meaning only values in [1, n] can ever matter, and the array already has exactly n slots available.  
>   
> The core idea: place every in range value v at index v minus 1 within the array itself, using it as its own hash structure, then scan once for the first index that does not hold its expected value.

Record every present value in a hash set with a single pass. Then check candidates 1, 2, 3, and so on against that set, which gives constant time average membership checks instead of a full rescan for each one.

---

## 9. Optimized Solution

Build a set of every present value, then scan upward from 1 for the first missing one.

### Dry run for nums = [3, 4, -1, 1]

| Step | Result |
|---|---|
| Build set from nums | {3, 4, -1, 1} |
| Check 1 | present |
| Check 2 | not present, return 2 |

![](../images/first-missing-positive/1784664483932-940482982.png)

*Optimized: record present values in a set, then scan upward from 1*

**python**

```python
def first_missing_positive(nums):
    present = set(nums)                                     # every value that actually appears
    candidate = 1
    while candidate in present:
        candidate += 1
    return candidate


if __name__ == "__main__":
    nums = [3, 4, -1, 1]
    print(first_missing_positive(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int firstMissingPositive(int[] nums) {
        Set<Integer> present = new HashSet<>();                    // every value that actually appears
        for (int num : nums) present.add(num);
        int candidate = 1;
        while (present.contains(candidate)) candidate++;
        return candidate;
    }

    public static void main(String[] args) {
        int[] nums = {3, 4, -1, 1};
        Main solution = new Main();
        System.out.println(solution.firstMissingPositive(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int firstMissingPositive(vector<int>& nums) {
    unordered_set<int> present(nums.begin(), nums.end());        // every value that actually appears
    int candidate = 1;
    while (present.count(candidate)) candidate++;
    return candidate;
}

int main() {
    vector<int> nums = {3, 4, -1, 1};
    cout << firstMissingPositive(nums) << endl;
    return 0;
}
```

### Why This Works

This works because once every present value is recorded in the set, checking whether a candidate is present becomes an O(1) average operation, so scanning upward from 1 correctly finds the smallest missing positive integer without ever rescanning the original array.

| Case | What Happens | Result |
|---|---|---|
| A candidate value is found in the set | The search moves on to the next larger candidate | The scan continues upward until a true gap is found |
| A candidate value is not found in the set | That candidate is returned immediately | The smallest missing positive integer is identified correctly |

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to build the set and at most n plus 1 checks.  
> **Space:** O(n), for the set holding every present value.

---

## 10. Further Optimization: In Place Index Marking

The answer can only ever be somewhere between 1 and n plus 1, so any value outside that range (negative, zero, or larger than n) can never be the answer and can be ignored entirely. This means the array itself, which already has exactly n slots, can be repurposed as the hash set: place every value v that falls in range [1, n] at index v minus 1, by repeatedly swapping it into position. After this placement pass, a second pass looks for the first index i where nums[i] does not equal i plus 1, and that missing value i plus 1 is the answer. If every position matches, the answer is n plus 1.

### Dry run for nums = [3, 4, -1, 1]

| Step | Array state |
|---|---|
| Start | [3, 4, -1, 1] |
| Index 0 holds 3, swap it to index 2 | [-1, 4, 3, 1] |
| Index 0 holds -1, out of range, skip | [-1, 4, 3, 1] |
| Index 1 holds 4, swap it to index 3 | [-1, 1, 3, 4] |
| Index 1 holds 1, swap it to index 0 | [1, -1, 3, 4] |
| Index 1 holds -1, out of range, skip | [1, -1, 3, 4] |
| Scan: index 1 should hold 2 but holds -1 | answer is 2 |

![](../images/first-missing-positive/1784664485679-55553036.png)

*Further optimization: place each value at its own index using the array itself*

**python**

```python
def first_missing_positive(nums):
    n = len(nums)
    for i in range(n):
        while 1 <= nums[i] <= n and nums[nums[i] - 1] != nums[i]:
            target = nums[i] - 1
            nums[i], nums[target] = nums[target], nums[i]           # place this value at its own index
    for i in range(n):
        if nums[i] != i + 1:
            return i + 1                                              # first index that does not match
    return n + 1


if __name__ == "__main__":
    nums = [3, 4, -1, 1]
    print(first_missing_positive(nums))
```

**java**

```java
public class Main {
    int firstMissingPositive(int[] nums) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            while (nums[i] >= 1 && nums[i] <= n && nums[nums[i] - 1] != nums[i]) {
                int target = nums[i] - 1;
                int temp = nums[i];
                nums[i] = nums[target];
                nums[target] = temp;                                       // place this value at its own index
            }
        }
        for (int i = 0; i < n; i++) {
            if (nums[i] != i + 1) return i + 1;                             // first index that does not match
        }
        return n + 1;
    }

    public static void main(String[] args) {
        int[] nums = {3, 4, -1, 1};
        Main solution = new Main();
        System.out.println(solution.firstMissingPositive(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int firstMissingPositive(vector<int>& nums) {
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {
        while (nums[i] >= 1 && nums[i] <= n && nums[nums[i] - 1] != nums[i]) {
            swap(nums[i], nums[nums[i] - 1]);                             // place this value at its own index
        }
    }
    for (int i = 0; i < n; i++) {
        if (nums[i] != i + 1) return i + 1;                               // first index that does not match
    }
    return n + 1;
}

int main() {
    vector<int> nums = {3, 4, -1, 1};
    cout << firstMissingPositive(nums) << endl;
    return 0;
}
```

### Code walkthrough

- The inner while loop keeps swapping the value currently at index i into its own rightful index, but only while that value is in range and not already correctly placed, which prevents any infinite loop from duplicate values.
- Values outside [1, n], such as -1 here, can never be correctly placed and are simply left where they are, since they can never be the answer anyway.
- The final scan finds the first index i whose value does not equal i plus 1, and that value, i plus 1, is exactly the smallest missing positive integer.

> **Time and Space Complexity**
> 
> **Time:** O(n), each value is swapped into place at most once overall, even though the inner while loop appears nested.  
> **Space:** O(1), the array itself is reused as the marking structure, no set needed.

---

## 11. Complexity Comparison

| Solution | Time | Space | Extra Structure | Interview Recommendation |
|---|---|---|---|---|
| Brute force (rescan per candidate) | O(n squared) | O(1) | None | Correct, but far too slow for large inputs. |
| Optimized (hash set) | O(n) | O(n) | A hash set of present values | A clear, easy to explain O(n) solution. |
| Further optimized (in place index marking) | O(n) | O(1) | None, the array itself is reused | The strongest answer, meeting both the time and space goal. |

---

## 12. Key Takeaways

This problem is the classic showcase for "index as a hash": whenever the answer is guaranteed to lie within a small known range tied to the array's own length, the array can often be rearranged in place to double as its own lookup structure.

### Common Mistakes

- Forgetting to bound the candidate range to [1, n], and trying to place values like 0, negatives, or numbers far larger than n, which would go out of bounds.
- Swapping without the equality check (nums[nums[i] minus 1] not already equal to nums[i]), which can cause an infinite loop when a value is duplicated.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An array with no positive numbers at all | The answer is always 1. |
| An array that already contains exactly 1 through n in some order | The answer is n plus 1. |
| Duplicate values | The equality check in the placement loop handles them safely without looping forever. |

### Interview Tips

State the key bounding insight early: with n elements, the answer can never exceed n plus 1, which is exactly what justifies reusing the array itself as a hash structure of size n.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this without extra space"**, think: index as a hash, place each in range value at index v minus 1 within the array itself.  
> If the interviewer says **"why is the answer bounded by n plus 1"**, think: there are only n values in the array, so at most n distinct positive integers starting from 1 can be present.  
> If the interviewer says **"what about duplicate values"**, think: the equality check before swapping prevents an infinite loop when a value is duplicated.

### Interview Follow-up Questions

- Why is the answer always guaranteed to be at most n plus 1?
- Why does the equality check in the while condition prevent an infinite loop on duplicate values?
- How would you adapt this approach to find the smallest missing non negative integer instead?
- How would you find the second smallest missing positive integer using a similar idea?
- Why is the overall time complexity still O(n) despite the nested while loop inside the for loop?

### Pattern Connections

- Contains Duplicate and Two Sum, whose hash based membership and lookup techniques are the more general purpose ancestor of the hash set version here.
- Missing Number, which also finds a missing value, but relies on a full known range and a sum or XOR trick rather than in place placement.
- Any problem where the answer is provably bounded by the array's own size, where the array itself can often be repurposed as its own hash structure instead of allocating new space.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(n) space. Further optimized (in place index marking): O(n) time, O(1) space.

---

## 13. Final Summary

- **Pattern:** hash set membership, further reduced to the "index as hash" trick, placing each in range value at its own index within the array itself.
- **Core Idea:** the answer is always bounded by n plus 1, so only values within [1, n] matter, and the array's own n slots are exactly enough to serve as a lookup structure by placing each value at index v minus 1.
- **Time:** O(n squared) for the brute force, O(n) for both optimized versions.
- **Space:** O(1) for the brute force, O(n) for the hash set version, O(1) for the in place index marking version.
- **Most Important Observation:** proving a tight bound on the answer (here, at most n plus 1) is often what unlocks reusing existing storage instead of allocating new space.
- **Interview Difficulty:** the hash set version is easy to derive; correctly implementing and reasoning about the in place swapping, especially the equality guard, is what shows real depth.
- **One line memory trick:** place every value at its own index, then find the first index that breaks the pattern.

---

# Practice in the code editor

## Problem

Given an unsorted integer array nums, return the smallest positive integer that is not present in nums.

You must implement an algorithm that runs in O(n) time and uses O(1) auxiliary space.

Positive means strictly greater than 0, so zeros and negative numbers never matter, and duplicates do not change the answer. If n is the length of nums, the answer is always between 1 and n + 1: it equals n + 1 exactly when nums contains every value 1, 2, ..., n.

Input format: the first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the smallest missing positive integer.

## Examples

**Example 1**

```
Input:  nums = [1,2,0]
Output: 3
```

The numbers in the range [1,2] are all in the array, so the smallest missing positive integer is 3.
**Example 2**

```
Input:  nums = [3,4,-1,1]
Output: 2
```

1 is in the array but 2 is missing.
**Example 3**

```
Input:  nums = [7,8,9,11,12]
Output: 1
```

The smallest positive integer 1 is missing.

## Constraints

- `1 <= nums.length <= 10^5`
- `-2^31 <= nums[i] <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

The answer must be somewhere between 1 and n + 1, since there are only n numbers, so at most n of the values 1 through n can actually be present.

</details>

<details><summary>Hint 2</summary>

Any value outside the range [1, n], including negatives, zero, and anything larger than n, can never be the answer, and can be treated as irrelevant clutter.

</details>

<details><summary>Hint 3</summary>

Use the array itself as a hash table: try to place each value v (where 1 <= v <= n) at index v - 1 by swapping, then scan through and the first index whose value doesn't match index + 1 reveals the answer.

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
    // Print the smallest missing positive integer, in O(n) time and O(1)
    // extra space (beyond the input array itself).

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
        // Print the smallest missing positive integer, in O(n) time and O(1)
        // extra space (beyond the input array itself).
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the smallest missing positive integer, in O(n) time and O(1)
    # extra space (beyond the input array itself).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the smallest missing positive integer, in O(n) time and O(1)
// extra space (beyond the input array itself).

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 0
```

Expected output:

```
3
```
**Test 2**

Input:

```
4
3 4 -1 1
```

Expected output:

```
2
```
**Test 3**

Input:

```
5
7 8 9 11 12
```

Expected output:

```
1
```

