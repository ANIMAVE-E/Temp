# Single Number III

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: bit-manipulation, hash-table · Category: Bit Manipulation

> Brute force to optimized: a hash map versus XOR combined with a bit based grouping split.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/single-number-iii  
Code editor: https://algorithmxlr8.io/solve-dsa/single-number-iii

## 1. Problem Statement

**Problem Summary:** Given an integer array nums where exactly two elements appear only once and every other element appears exactly twice, find the two elements that appear only once, in any order.

![](../images/single-number-iii/1784882575638-956214747.png)

*Input flows through XOR-all-then-split-by-a-differing-bit to reveal both singles*

| Field | Detail |
|---|---|
| Problem Summary | Find the two values that occur exactly once in an array where every other value occurs exactly twice. |
| Input | An integer array nums where exactly two elements appear once and all others appear exactly twice. |
| Output | The two singly occurring values, in any order. |
| Constraints | 2 <= nums.length <= 3 * 10^4, values fit within a signed 32-bit integer. |
| Requirements | The order of the two returned values does not need to be stable since either order is accepted, and no in-place mutation of the input array is required. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bit Manipulation: XOR cancellation extended with a bit-based grouping split |
| Difficulty | Intermediate |
| Tags | Bit Manipulation, XOR, Hash Table (brute force alternative) |
| Interview Focus | Extending the single-XOR trick to two unknowns by splitting on a differing bit |

---

## 3. Understand the Problem

Given an integer array **nums** where exactly two elements appear only once and every other element appears exactly twice, find the two elements that appear only once, in any order.

> **Analogy: Two Unpaired Socks in a Laundry Basket**
> 
> Like the single unpaired sock problem, but this time exactly two socks are missing their partners instead of just one, requiring a way to tell the two lone socks apart from each other as well as from the paired ones.

![](../images/single-number-iii/1784710800688-445350090.png)

*XOR everything, then use one differing bit to split into two groups, each canceling down to one single value*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 1, 3, 2, 5]

| Step | Result | Why |
|---|---|---|
| 1 and 2 each appear twice, 3 and 5 each appear once | 3 and 5 are the two singles | Every value that appears exactly twice contributes nothing once XOR cancellation is applied, leaving only the two singles as candidates |
| Answer | [3, 5] (in any order) | The problem does not require a specific order between the two returned values |

### Example: nums = [-1, 0]

| Step | Result | Why |
|---|---|---|
| Both values appear only once, with nothing else in the array | both are singles | With no duplicates present at all, every value in the array is by definition one of the two singles being searched for |
| Answer | [-1, 0] (in any order) | Two's complement makes -1 and 0 behave identically to any other integers under XOR |

### Edge case: nums = [0, 1]

With exactly two elements and no repeats at all, both are trivially the two singles being searched for, **[1, 0]** or **[0, 1]** (order does not matter).

---

## 5. How Should We Think?

The 'find the one value that appears once' version of this problem is solved by XORing everything together, since every paired value cancels out. Here there are two unknowns instead of one, so it helps to ask what happens when that same trick is applied directly.

> 💡 **How Should We Think?**
> 
> Observation 1: XORing the entire array together does not reveal either single value directly, since it produces the XOR of the two singles combined, not each one individually.  
>   
> Observation 2: That combined XOR value cannot be zero, because the two singles are guaranteed to be different from each other, so at least one bit position must differ between them.  
>   
> Observation 3: Any bit position where they differ can be used to split every number in the array into two groups, and crucially, every paired value has identical bits in both copies, so both copies of any pair always land in the same group together.  
>   
> Observation 4: That means each group contains exactly one of the two singles plus a complete set of intact pairs, so XORing within each group separately cancels its pairs and leaves that group's one single value behind.  
>   
> So instead of solving for two unknowns at once, the differing bit lets the array be split into two independent 'exactly one unknown' subproblems, each solvable with the same trick that works for one single value.

This split-by-a-differing-bit idea is exactly what separates the brute force hash map approach below from the optimized solution.

---

## 6. Brute Force Solution

Count every value's frequency using a hash map built in one pass, then collect the two values whose count is exactly 1.

### Step by step algorithm

- Build a frequency count for every value in the array.
- Collect every value whose count is exactly 1.

**java**

```java
import java.util.*;

public class Main {
    int[] singleNumber(int[] nums) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int num : nums) {
            counts.put(num, counts.getOrDefault(num, 0) + 1);          // tally every value's frequency
        }
        List<Integer> singles = new ArrayList<>();
        for (Map.Entry<Integer, Integer> entry : counts.entrySet()) {
            if (entry.getValue() == 1) singles.add(entry.getKey());
        }
        return new int[]{singles.get(0), singles.get(1)};
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, 2, 1, 3, 2, 5};
        int[] result = solution.singleNumber(nums);
        System.out.println(result[0] + " " + result[1]);
    }
}
```

**python**

```python
def single_number(nums):
    counts = {}
    for num in nums:
        counts[num] = counts.get(num, 0) + 1                    # tally every value's frequency
    return [value for value, count in counts.items() if count == 1]


if __name__ == "__main__":
    nums = [1, 2, 1, 3, 2, 5]
    print(single_number(nums))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> singleNumber(vector<int>& nums) {
    unordered_map<int, int> counts;
    for (int num : nums) counts[num]++;                              // tally every value's frequency
    vector<int> singles;
    for (auto& entry : counts) {
        if (entry.second == 1) singles.push_back(entry.first);
    }
    return singles;
}

int main() {
    vector<int> nums = {1, 2, 1, 3, 2, 5};
    vector<int> result = singleNumber(nums);
    cout << result[0] << " " << result[1] << endl;
    return 0;
}
```

### Why the code is written this way

- Building a full frequency count first guarantees every value's true occurrence count is known before any values are collected, avoiding any risk of missing a single.
- Filtering for count equal to 1 after the full pass is complete directly matches the problem's definition of the values being searched for.
- This approach works for any number of single values, not just exactly two, though it uses more memory than the structure of this specific problem requires.

---

## 7. Analyze the Brute Force

Every value's true count is directly computed, so both single values are correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to count, one pass over the distinct values.  
> **Space:** O(n), for the frequency map in the worst case.

**Limitation:** a hash map uses more memory than necessary, when the same "everything paired except some exceptions" structure that made simple XOR work for one single value can be extended, with one extra clever step, to handle exactly two single values in O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why brute force is limited: it needs a hash map sized to the number of distinct values, using O(n) extra space when the structure of this specific problem allows much less.  
>   
> What it wastes: it tracks an exact count for every value, when only the two singles actually need to be found.  
>   
> Can we avoid the wasted work: yes. XORing the whole array cancels every pair automatically, though this alone only produces the combined XOR of the two singles, not each one separately.  
>   
> Can the results combine into one step: yes. Using any bit where that combined XOR is 1 to split the array into two groups turns "find two singles" into two independent "find one single" subproblems, each solvable with a plain XOR pass.

XOR every element of the array together. Every paired value cancels out, leaving exactly the XOR of the two single values. Since the two single values are different from each other, this combined XOR is guaranteed to have at least one set bit, a position where the two singles differ. Using that one differing bit to split every number in the array into two groups (based on whether they have that bit set), each group ends up containing one of the two singles plus a complete set of pairs (since every paired value has identical bits, both copies always land in the same group), so XORing within each group in isolation cancels the pairs and reveals that group's single value.

---

## 9. Optimized Solution

XOR everything to find a differing bit, then split into two groups using that bit and XOR each group separately.

### Dry run for nums = [1, 2, 1, 3, 2, 5]

| Step | Result | Why |
|---|---|---|
| XOR every element together | 1 xor 2 xor 1 xor 3 xor 2 xor 5 = 3 xor 5 = 6 (binary 110) | Every paired value (1 and 2) cancels out in the running XOR, leaving only the XOR of the two singles, 3 and 5 |
| Pick the lowest set bit of 6 (bit 1, value 2) | this bit differs between the two singles | Since 6 is nonzero, at least one bit must be set, and any set bit is guaranteed to differ between 3 and 5 |
| Group A: numbers with bit 1 set (2, 3, 2) | XOR within group A: 2 xor 3 xor 2 = 3 | Both copies of 2 share bit 1 and land together in this group, so they cancel, leaving only the single value 3 |
| Group B: numbers with bit 1 not set (1, 1, 5) | XOR within group B: 1 xor 1 xor 5 = 5 | Both copies of 1 share the same bit pattern and land together here too, canceling and leaving only the single value 5 |
| Answer | [3, 5] | Each group's leftover XOR is exactly one of the two original single values |

![](../images/single-number-iii/1784710802282-544134604.png)

*Optimized: split into two groups using a differing bit, XOR each group to reveal one single each*

**java**

```java
import java.util.*;

public class Main {
    int[] singleNumber(int[] nums) {
        int xorAll = 0;
        for (int num : nums) xorAll ^= num;                             // combined XOR of the two single values
        int lowestSetBit = xorAll & (-xorAll);                              // isolates one bit where the singles differ
        int groupA = 0, groupB = 0;
        for (int num : nums) {
            if ((num & lowestSetBit) != 0) {
                groupA ^= num;                                                 // this group cancels down to one single
            } else {
                groupB ^= num;                                                  // this group cancels down to the other single
            }
        }
        return new int[]{groupA, groupB};
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, 2, 1, 3, 2, 5};
        int[] result = solution.singleNumber(nums);
        System.out.println(result[0] + " " + result[1]);
    }
}
```

**python**

```python
def single_number(nums):
    xor_all = 0
    for num in nums:
        xor_all ^= num                                          # combined XOR of the two single values
    lowest_set_bit = xor_all & (-xor_all)                          # isolates one bit where the singles differ
    group_a, group_b = 0, 0
    for num in nums:
        if num & lowest_set_bit:
            group_a ^= num                                             # this group cancels down to one single
        else:
            group_b ^= num                                              # this group cancels down to the other single
    return [group_a, group_b]


if __name__ == "__main__":
    nums = [1, 2, 1, 3, 2, 5]
    print(single_number(nums))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> singleNumber(vector<int>& nums) {
    int xorAll = 0;
    for (int num : nums) xorAll ^= num;                               // combined XOR of the two single values
    int lowestSetBit = xorAll & (-xorAll);                                // isolates one bit where the singles differ
    int groupA = 0, groupB = 0;
    for (int num : nums) {
        if (num & lowestSetBit) {
            groupA ^= num;                                                   // this group cancels down to one single
        } else {
            groupB ^= num;                                                    // this group cancels down to the other single
        }
    }
    return {groupA, groupB};
}

int main() {
    vector<int> nums = {1, 2, 1, 3, 2, 5};
    vector<int> result = singleNumber(nums);
    cout << result[0] << " " << result[1] << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a constant number of passes over the array.  
> **Space:** O(1), only a handful of running values are kept.

### Why This Works

The full-array XOR cancels every paired value, since XORing any value with itself is 0, leaving only the XOR of the two unknown singles. That combined value must be nonzero because the two singles are different, and any bit where it is 1 marks a position where the two singles disagree. Splitting the array on that bit is safe precisely because a pair's two identical copies always share the same bit pattern, so they are guaranteed to fall into the same group and cancel there, leaving each group holding exactly one clean single value.

| Value Type | Behavior at the Chosen Bit | Which Group | Net Effect After XOR |
|---|---|---|---|
| A pair's two copies | Both copies have identical bits, so both share the same bit value at the chosen position | Both land in the same group | The two identical copies cancel each other via XOR, contributing 0 |
| The first single value | Has one specific value at the chosen bit | Lands in exactly one group | Nothing to cancel it with, so it survives as that group's answer |
| The second single value | Has the opposite value at the chosen bit, since this is exactly why the bit was chosen | Lands in the other group | Nothing to cancel it with either, so it survives as the other group's answer |

### Code walkthrough

- xorAll accumulates the XOR of the entire array in one pass, which collapses to just the XOR of the two singles since every pair cancels.
- xorAll AND negative xorAll isolates only the lowest set bit of xorAll, a simple and reliable way to grab any one bit where the two singles are known to differ.
- The second pass routes each number into groupA or groupB based on that one bit, and XORing within each group separately reveals that group's single value once its pairs cancel out.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute Force (Hash Map) | O(n) | O(n) | N/A, order of the pair does not matter | Correct but uses more memory than the problem's structure requires |
| Optimized (XOR + Bit Grouping) | O(n) | O(1) | N/A, order of the pair does not matter | Preferred solution, extends single-XOR cancellation to two unknowns |

---

## 11. Key Takeaways

The key insight extending single number XOR cancellation to two unknowns is that any bit where the two singles differ can be used to partition the whole array so that every pair stays together in the same group, guaranteeing each group cancels down to exactly one of the two answers.

### Common Mistakes

- Forgetting that any differing bit works for the split, not just the lowest one, though the lowest set bit is the simplest to isolate using x AND negative x.
- Assuming a single overall XOR pass alone can separate two unknown values without the grouping step, which is not possible without first splitting into two independent groups.
- Trying to figure out ahead of time which single belongs in which group, when the whole point of the bit-based split is that it works correctly without knowing either single value in advance.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The two singles differ in every bit position | Still works correctly since only one differing bit is ever needed for the split |
| Negative numbers | The bitwise operations handle these identically through their two's complement representation |
| The array has exactly two elements with no pairs at all | Both elements are trivially the two singles, and the XOR-and-split logic still produces the correct result |

### Interview Tips

- Draw the grouping step explicitly: show why every paired value, having identical bits, always lands in the same group together, which is the detail that makes the whole trick provably correct.

> **If The Interviewer Says This, Think This**
> 
> If they say "can you do this in O(1) space", think about reusing the same XOR cancellation trick that works for a single unknown, applied twice via a grouping split.  
> If they ask "what if there were three or more single values instead of two", think about why the clean bit-based split argument breaks down beyond two unknowns.  
> If they ask "why does the grouping never separate a pair", think about why two identical numbers always share every bit, including the one chosen for splitting.

### Interview Follow-up Questions

- What if the array had exactly one single value instead of two? How would the solution simplify?
- Why does this bit-based grouping approach not extend cleanly to three or more single values?
- Could you solve this using a hash set instead of full frequency counting, and would that improve the brute force?
- How would you verify, without extra data structures, that your two answers are correct?

### Pattern Connections

- Single Number, the one-unknown version of this same XOR cancellation idea.
- Single Number II, where each non-single value appears three times instead of two, requiring a different bit-counting approach.
- Hamming Distance and Sum of Two Integers, other problems built on the same "XOR reveals structure, then act on it" family of ideas.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (XOR plus bit based grouping): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** XOR cancellation extended with a bit-based grouping split
- **Core Idea:** XOR the whole array to get the combined XOR of the two singles, then split on any bit where they differ so each group cancels down to one single
- **Time:** O(n) for both approaches
- **Space:** O(1) for the optimized solution, O(n) for brute force
- **Most Important Observation:** any bit where the combined XOR is set is guaranteed to separate the two singles into different groups without ever splitting a pair
- **Interview Difficulty:** Intermediate, a natural follow-up once Single Number is understood
- **One-line memory trick:** XOR reveals the combined difference, then a differing bit turns two unknowns into two separate one-unknown problems

---

# Practice in the code editor

## Problem

Given an integer array nums, in which exactly two elements appear only once and all the other elements appear exactly twice. Find the two elements that appear only once.

You must write an algorithm that runs in linear runtime complexity and uses only constant extra space.

The two single elements are always different from each other. LeetCode accepts them in any order, but this judge requires them in ascending order (smaller value first) so that the output is unique.

Input format: The first line contains an integer n, the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the two elements that appear only once, in ascending order, separated by a single space.

## Examples

**Example 1**

```
Input:  nums = [1,2,1,3,2,5]
Output: [3,5]
```

1 and 2 each appear twice, while 3 and 5 appear once. In ascending order they are 3 and 5.
**Example 2**

```
Input:  nums = [-1,0]
Output: [-1,0]
```

Both elements appear once. In ascending order they are -1 and 0.

## Constraints

- `2 <= nums.length <= 3 * 10^4`
- `-2^31 <= nums[i] <= 2^31 - 1`
- `Each integer in nums will appear twice, only two integers will appear once`

## Hints

<details><summary>Hint 1</summary>

XOR-ing every element together cancels out all the paired duplicates, leaving you with the XOR of just the two unique numbers, not either one individually.

</details>

<details><summary>Hint 2</summary>

Since the two unique numbers are different, their XOR has at least one bit set; pick any one such bit to use as a separator.

</details>

<details><summary>Hint 3</summary>

Split all the numbers into two groups based on whether that chosen bit is set or not, then XOR each group separately. Since the two unique numbers must fall into different groups (they differ at that bit), while every duplicate pair falls entirely into one group or the other, each group's XOR isolates exactly one of the two unique numbers.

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
    // Print the two elements that appear exactly once, space-separated in
    // ascending order.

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
        // Print the two elements that appear exactly once, space-separated in
        // ascending order.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the two elements that appear exactly once, space-separated in
    # ascending order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the two elements that appear exactly once, space-separated in
// ascending order.

```

## Sample test cases

**Test 1**

Input:

```
6
1 2 1 3 2 5
```

Expected output:

```
3 5
```

