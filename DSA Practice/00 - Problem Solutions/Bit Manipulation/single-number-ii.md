# Single Number II

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: a hash map versus per bit position modulo 3 counting versus a single pass bitmask state machine.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/single-number-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/single-number-ii

## 1. Problem Statement

Given an integer array **nums** where every element appears exactly three times except for one element which appears only once, find that single element.

![](../images/single-number-ii/1784883714432-633255487.png)

*Every element repeats three times except one; count each bit modulo 3 to isolate it*

| Aspect | Detail |
|---|---|
| Input | nums, where every element appears exactly 3 times except one which appears exactly once |
| Output | The single element that does not repeat three times |
| Goal | Find that element in O(n) time using O(1) extra space, without a frequency map |
| Constraints | 1 <= nums.length <= 30000, exactly one element appears once and every other element appears exactly 3 times |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every element repeats a fixed number of times (3) except one | Bit-counting-by-position: count how many numbers have each bit set, then reduce modulo the repeat count |
| Plain XOR cancellation (works for pairs) does not directly apply | A modulo-k generalization of XOR cancellation, or a bitmask state machine tracking counts mod k |
| O(1) extra space is expected | Rules out a hash map; points toward per-bit-position or bitmask-based counting |

---

## 3. Understand the Problem

Given an integer array **nums** where every element appears exactly three times except for one element which appears only once, find that single element.

> **Analogy: The One Item Missing Its Usual Set of Three**
> 
> Like a warehouse shelf where every item type is normally stocked in sets of exactly three identical units, except for one lone item that only has a single unit, and the task is to spot it.

![](../images/single-number-ii/1784710959017-428780358.png)

*Every value appears exactly three times except one, which needs to be found*

---

## 4. Understand with Examples

### Example: nums = [2, 2, 3, 2]

| Step | Result | Why |
|---|---|---|
| 2 appears three times, 3 appears once | 3 is the lone value | Every other value's count is a multiple of 3 (here exactly 3), while 3's count is exactly 1 |
| Answer | 3 | 3 is the only value whose frequency is not a multiple of 3 |

### Example: nums = [0, 1, 0, 1, 0, 1, 99]

| Step | Result | Why |
|---|---|---|
| 0 and 1 each appear three times, 99 appears once | 99 is the lone value | 0 and 1's counts are multiples of 3 (each exactly 3), while 99's count is exactly 1 |
| Answer | 99 | 99 is the only value whose frequency breaks the pattern of appearing exactly three times |

### Edge case: a single element array

With only one element and nothing else to compare against, that element is trivially the answer.

---

## 5. How Should We Think?

This is the natural next step after the "everything paired, one exception" version of Single Number: here everything is tripled instead of paired, and that single change is enough to break the usual XOR trick completely.

> 💡 **Building the Intuition**
> 
> Observation 1: XOR cancels a value with itself an even number of times, since XOR-ing anything with itself twice returns to 0; but XOR-ing a value with itself three times just leaves the value unchanged, not canceled, so a plain XOR of the whole array does not isolate the single element here.  
>   
> Observation 2: Looking at just one bit position across the whole array, every repeated value contributes either 3 set bits or 0 set bits at that position (3 identical copies of the same bit), so the total count of set bits at that position, taken modulo 3, is entirely determined by the single unique value's bit there.  
>   
> Observation 3: If the total set-bit count at a position is a multiple of 3, the single value's bit there is 0; if the remainder is 1, its bit there is 1 (it can never be 2, since only one number contributes an "extra" unpaired bit).  
>   
> Observation 4: Repeating this per-bit-position count across all 32 bits and assembling the results reconstructs the single value one bit at a time, all without ever forming a hash map.  
>   
> Whenever XOR cancellation breaks because values repeat k times instead of twice, count each bit position's occurrences and reduce modulo k instead of relying on XOR's built-in cancel-in-pairs behavior.

This bit-by-bit modulo counting is the direct generalization of the twice-repeated version's XOR trick, and it is itself just the first of two techniques this problem teaches, since the per bit position counting can later be compressed even further into a single pass.

---

## 6. Brute Force Solution

Count every value's frequency using a hash map, then return the value whose count is exactly 1.

### Step by step algorithm

- Build a frequency count for every value in the array.
- Return the value whose count equals 1.

**python**

```python
def single_number(nums):
    counts = {}
    for num in nums:
        counts[num] = counts.get(num, 0) + 1                    # tally every value's frequency
    for value, count in counts.items():
        if count == 1:
            return value
    return -1


if __name__ == "__main__":
    print(single_number([2, 2, 3, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int singleNumber(int[] nums) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int num : nums) {
            counts.put(num, counts.getOrDefault(num, 0) + 1);          // tally every value's frequency
        }
        for (Map.Entry<Integer, Integer> entry : counts.entrySet()) {
            if (entry.getValue() == 1) return entry.getKey();
        }
        return -1;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.singleNumber(new int[]{2, 2, 3, 2}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int singleNumber(vector<int>& nums) {
    unordered_map<int, int> counts;
    for (int num : nums) counts[num]++;                              // tally every value's frequency
    for (auto& entry : counts) {
        if (entry.second == 1) return entry.first;
    }
    return -1;
}

int main() {
    vector<int> nums = {2, 2, 3, 2};
    cout << singleNumber(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- counts.get(num, 0) + 1 / getOrDefault(num, 0) + 1 safely builds up each value's frequency without a separate existence check the first time a value is seen.
- The second loop scans the completed frequency map rather than the original array, since a value's true final count is only known after every occurrence has been tallied.
- Returning -1 as a fallback is unreachable under this problem's guarantee that exactly one value has count 1, but it keeps the function's return type well-defined in all three languages.

---

## 7. Analyze the Brute Force

Every value's true count is directly computed, so the one value appearing only once is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to count, one pass over the distinct values.  
> **Space:** O(n), for the frequency map in the worst case.

**Limitation:** plain XOR cancellation (which solves the twice-repeated version of this problem) does not directly apply here, since XORing a value with itself three times leaves the value unchanged rather than canceling it, so a different bit level trick is needed to reach O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force spends O(n) extra space on a frequency map purely to later ask one simple question: which value's count is not a multiple of 3? Answering that question does not actually require remembering every value's exact count, only remembering enough per bit position to know whether the running total there is currently 0, 1, or 2 modulo 3, information a handful of integers can track instead of an entire hash map. Looking at the array one bit position at a time, rather than one value at a time, replaces value-keyed counting with position-keyed counting, and a position's count only ever needs to be known modulo 3, a tiny, bounded amount of information, not a full integer counter.

Consider each of the 32 bit positions independently. Since every repeated value contributes a multiple of 3 to the total count of set bits at any given position, the remainder of that total count modulo 3 reveals exactly what the single unique value's bit is at that position (a remainder of 1 means it is set, a remainder of 0 means it is not). Building up the answer bit by bit this way reconstructs the single value directly.

---

## 9. Optimized Solution

For each bit position, count how many numbers have it set, and take that count modulo 3.

### Dry run for nums = [0, 1, 0, 1, 0, 1, 99] (99 is binary 1100011)

| Bit position | Count of set bits | Count modulo 3 | Answer bit | Why |
|---|---|---|---|---|
| bit 0 | 3 (three 1s) plus 1 (from 99) = 4 | 4 mod 3 = 1 | 1 | The three 1s each contribute a set bit at position 0, and 99 (ending in ...011) contributes one more, totaling 4, which leaves remainder 1 |
| bit 1 | 3 (three 1s) plus 1 (from 99) = 4 | 4 mod 3 = 1 | 1 | The same three 1s each contribute a set bit at position 1 too, plus 99 contributes one more, again totaling 4 with remainder 1 |
| bit 5 | 1 (only from 99) | 1 mod 3 = 1 | 1 | Only 99 has bit 5 set; 0 and 1 never reach that high a bit, so the count is exactly 1, already the single value's own contribution |
| bit 6 | 1 (only from 99) | 1 mod 3 = 1 | 1 | Only 99 has bit 6 set, the same reasoning as bit 5 |

![](../images/single-number-ii/1784710961440-691496452.png)

*Optimized: for each bit, the total set count modulo 3 reveals the single value's bit*

**python**

```python
def single_number(nums):
    answer = 0
    for bit in range(32):
        count = 0
        for num in nums:
            if (num >> bit) & 1:
                count += 1                                            # how many numbers have this bit set
        if count % 3 == 1:
            answer |= (1 << bit)                                        # the single value has this bit set
    if answer >= 2**31:                                                  # convert back to a signed 32 bit value
        answer -= 2**32
    return answer


if __name__ == "__main__":
    print(single_number([0, 1, 0, 1, 0, 1, 99]))
```

**java**

```java
import java.util.*;

public class Main {
    int singleNumber(int[] nums) {
        int answer = 0;
        for (int bit = 0; bit < 32; bit++) {
            int count = 0;
            for (int num : nums) {
                if (((num >> bit) & 1) == 1) count++;                          // how many numbers have this bit set
            }
            if (count % 3 == 1) {
                answer |= (1 << bit);                                            // the single value has this bit set
            }
        }
        return answer;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.singleNumber(new int[]{0, 1, 0, 1, 0, 1, 99}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int singleNumber(vector<int>& nums) {
    int answer = 0;
    for (int bit = 0; bit < 32; bit++) {
        int count = 0;
        for (int num : nums) {
            if ((num >> bit) & 1) count++;                                    // how many numbers have this bit set
        }
        if (count % 3 == 1) {
            answer |= (1 << bit);                                              // the single value has this bit set
        }
    }
    return answer;
}

int main() {
    vector<int> nums = {0, 1, 0, 1, 0, 1, 99};
    cout << singleNumber(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(32 times n), 32 passes over the array, one per bit position.  
> **Space:** O(1) extra, only a counter per bit position is kept.

### Why This Works

Since every repeated value contributes its bit at a given position exactly 3 times (all 3 copies share the same bit pattern), the repeated values always add a multiple of 3 to that position's total set-bit count. Only the single unique value can break that multiple-of-3 pattern, contributing either 0 or 1 extra, so the remainder after dividing by 3 exactly recovers the single value's own bit at that position, with no other information needed.

| Total set-bit count mod 3 | Single value's bit at this position |
|---|---|
| 0 | 0 (the single value does not have this bit set) |
| 1 | 1 (the single value has this bit set) |

### Code walkthrough

- The outer loop runs bit from 0 to 31, one iteration per bit position in a 32-bit integer.
- (num >> bit) & 1 isolates exactly one bit of num, shifting the bit of interest down to position 0 and masking away everything else.
- count % 3 == 1 checks the remainder directly rather than checking count == 1 or count == 4, since the actual total can be any multiple of 3 plus 0 or 1 depending on how many values happen to be in the array.
- The final answer >= 2**31 check (Python only) converts the accumulated bit pattern back into a signed 32-bit integer, since Python has no fixed-width integer overflow the way Java and C++ do natively.

---

## 10. Further Optimization: Single Pass Bitmask State Machine

The 32 pass approach can be replaced by a single pass over the array using two accumulator bitmasks that together track, for each bit position, how many times (modulo 3) that bit has been seen so far, cycling through the states 0, 1, and 2 as each new number is processed. This achieves the same result in one pass over the array instead of 32 separate passes, a genuine reduction in total work even though the asymptotic time complexity class stays the same.

### Dry run for the state transitions on a single bit position, processing three 1s in a row

| Step | ones accumulator bit | twos accumulator bit | Meaning |
|---|---|---|---|
| Start | 0 | 0 | seen 0 times so far |
| After first 1 | 1 | 0 | seen 1 time so far |
| After second 1 | 0 | 1 | seen 2 times so far |
| After third 1 | 0 | 0 | seen 3 times so far, cycled back to 0 |

![](../images/single-number-ii/1784710963307-723391700.png)

*Further optimization: two accumulator bitmasks track each bit's count modulo 3 in a single pass*

**python**

```python
def single_number(nums):
    ones, twos = 0, 0
    for num in nums:
        ones = (ones ^ num) & ~twos                              # update which bits have been seen exactly once
        twos = (twos ^ num) & ~ones                                # update which bits have been seen exactly twice
    return ones


if __name__ == "__main__":
    print(single_number([2, 2, 3, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int singleNumber(int[] nums) {
        int ones = 0, twos = 0;
        for (int num : nums) {
            ones = (ones ^ num) & ~twos;                                  // update which bits have been seen exactly once
            twos = (twos ^ num) & ~ones;                                    // update which bits have been seen exactly twice
        }
        return ones;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.singleNumber(new int[]{2, 2, 3, 2}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int singleNumber(vector<int>& nums) {
    int ones = 0, twos = 0;
    for (int num : nums) {
        ones = (ones ^ num) & ~twos;                                    // update which bits have been seen exactly once
        twos = (twos ^ num) & ~ones;                                      // update which bits have been seen exactly twice
    }
    return ones;
}

int main() {
    vector<int> nums = {2, 2, 3, 2};
    cout << singleNumber(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass over the array.  
> **Space:** O(1), only the two accumulator bitmasks are kept.

### Code walkthrough

- ones and twos each start at 0 and together encode, per bit position, whether that bit has been seen 0 times (both 0), 1 time (ones bit set), or 2 times (twos bit set) modulo 3, cycling back to 0 on the third occurrence.
- ones = (ones ^ num) & ~twos updates ones for every bit of num, but only for bits that are not currently marked as "seen twice" in twos, which is what keeps the cycle from advancing past state 2 incorrectly.
- twos = (twos ^ num) & ~ones runs the same kind of update for twos, using the already-updated ones to decide which bits are eligible, so the two accumulators always transition together through the correct 0 to 1 to 2 to 0 cycle.
- After the full pass, ones holds exactly the bits seen a number of times congruent to 1 modulo 3, which is exactly the single value's own bit pattern, so ones is returned directly with no further per-bit reconstruction needed.

---

## 11. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (hash map frequency count) | O(n) | O(n) | Simple and correct, but does not meet the O(1) space bar this problem aims for |
| Optimized (per bit position modulo 3 counting) | O(32n), effectively O(n) | O(1) | Meets the O(1) space requirement using 32 separate passes over the array |
| Further optimized (bitmask state machine) | O(n) | O(1) | Same O(1) space, but collapses the 32 separate passes into a single pass using two accumulator bitmasks |

---

## 12. Key Takeaways

This problem generalizes single number cancellation from "everything paired, one exception" to "everything tripled, one exception", and its further round shows how a per bit position modulo counting idea can be compressed into a single pass state machine using just two bitmasks, a technique that itself generalizes further to "every value appears k times except one" for other values of k.

### Common mistakes

- Trying to apply plain XOR cancellation directly: XOR-ing a value with itself three times leaves it unchanged rather than canceling it, so the twice-repeated version's trick simply does not transfer here.
- Getting the ones and twos update order backwards in the single pass state machine: since twos's update depends on the already-updated ones, computing them in the wrong order breaks the intended 0 to 1 to 2 to 0 cycling.
- Checking count == 1 instead of count % 3 == 1 in the per-bit approach: the actual total set-bit count at a position can be any multiple of 3 plus 0 or 1, not just exactly 0 or 1, once the array has more than a handful of elements.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single element array | Trivially its own answer, since there is nothing to compare it against under either approach |
| Negative numbers | Handled identically through two's complement bit representation, without any special casing |

### Interview tips

- Present the 32 pass modulo counting approach first, since its reasoning is easier to explain clearly, then offer the two bitmask state machine as a further refinement once the core idea is understood.

> **If The Interviewer Says This, Think This**
> 
> "Every element appears k times except one," for a k other than 2, signals that plain XOR cancellation will not work directly, pointing toward per-bit-position counting modulo k, and potentially a further bitmask state machine refinement.

### Interview Follow-up Questions

- How would this generalize to every element appearing k times except one, for an arbitrary k? The same per-bit modulo-k counting works directly; the two-accumulator state machine generalizes to more accumulators (enough to represent counts 0 through k minus 1) but grows more intricate to implement correctly.
- What if there could be two different single-appearing values instead of one? A different technique is needed, since a single 32-pass modulo-3 count would blend both values' bits together; separating them typically needs an extra partitioning step based on a bit where the two values differ.
- Can the single pass state machine be derived without seeing it in advance? Yes, by starting from the per bit position modulo 3 counting insight and asking how to track a 0/1/2 cycle using bitwise operations instead of an explicit counter per bit.

### Pattern Connections

- Direct generalization of the classic Single Number problem (values paired, one exception) to values tripled, one exception.
- Same "reduce a per-bit count modulo something" idea as Total Hamming Distance, though there the modulo was implicit through multiplication rather than an explicit remainder.
- The two-accumulator bitmask state machine is a small instance of the broader finite-state-machine-via-bitwise-operations technique, also seen in problems tracking a handful of possible states per bit or per element without any extra data structure.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (per bit position modulo 3 counting): O(32 times n) time, O(1) space.  
> Further optimized (bitmask state machine): O(n) time, O(1) space, in a single pass.

---

## 13. Final Summary

- **Pattern:** Per-bit-position modulo-k counting (here k = 3) to isolate a single non-repeating value
- **Core Idea:** A value repeated exactly 3 times contributes a multiple of 3 to each bit position's total set-bit count, so the remainder modulo 3 reveals the single value's bits directly
- **Time:** O(n) for both the modulo-3 counting version (with a fixed 32x factor) and the single-pass bitmask state machine
- **Space:** O(1) extra for both optimized approaches, O(n) for the brute force
- **Most Important Observation:** XOR cancellation only works for pairs; a repeat count of 3 needs modulo-3 reasoning instead, whether done per bit position across 32 passes or compressed into a single pass with two accumulator bitmasks
- **Interview Difficulty:** Medium to Hard
- **One-line memory trick:** Tripled values vanish mod 3, the lone value is the remainder

---

# Practice in the code editor

## Problem

Given an integer array nums where every element appears three times except for one, which appears exactly once. Find the single element and return it.

You must implement a solution with a linear runtime complexity and use only constant extra space.

Exactly one value occurs once and every other value occurs exactly three times, so the answer always exists and is unique. Values can be negative and can be as large as the full 32-bit signed range, and the copies of a value do not have to be next to each other.

Input format: The first line contains an integer n, the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the single element that appears only once.

## Examples

**Example 1**

```
Input:  nums = [2,2,3,2]
Output: 3
```

2 appears three times and 3 appears once.
**Example 2**

```
Input:  nums = [0,1,0,1,0,1,99]
Output: 99
```

0 and 1 each appear three times, while 99 appears only once.
**Example 3**

```
Input:  nums = [5,5,5,7]
Output: 7
```

5 appears three times and 7 appears once.

## Constraints

- `1 <= nums.length <= 3 * 10^4`
- `-2^31 <= nums[i] <= 2^31 - 1`
- `Each element in nums appears exactly three times except for one element which appears once`

## Hints

<details><summary>Hint 1</summary>

A simple XOR trick works when duplicates come in pairs, but here duplicates come in triples, so plain XOR no longer cancels them out.

</details>

<details><summary>Hint 2</summary>

Look at each bit position independently: since every duplicated number contributes its bit exactly 3 times (a multiple of 3), the total count of set bits at that position, taken modulo 3, reveals only the single unique number's bit there.

</details>

<details><summary>Hint 3</summary>

Sum up how many numbers have each bit position set, take that count modulo 3 for every position, and reassemble the answer bit by bit from those results.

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
    // Print the single element that does not appear exactly three times.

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
        // Print the single element that does not appear exactly three times.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the single element that does not appear exactly three times.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the single element that does not appear exactly three times.

```

## Sample test cases

**Test 1**

Input:

```
4
2 2 3 2
```

Expected output:

```
3
```
**Test 2**

Input:

```
7
0 1 0 1 0 1 99
```

Expected output:

```
99
```

