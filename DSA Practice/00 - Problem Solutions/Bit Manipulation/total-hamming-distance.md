# Total Hamming Distance

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: checking every pair directly versus per bit position set/unset counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/total-hamming-distance  
Code editor: https://algorithmxlr8.io/solve-dsa/total-hamming-distance

## 1. Problem Statement

Given an integer array **nums**, return the sum of the Hamming distances between every pair of numbers in the array.

![](../images/total-hamming-distance/1784883477069-489202222.png)

*Reorder the pairwise sum: count set vs unset bits at each position instead of forming every pair*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array |
| Output | The sum of the Hamming distance over every pair (i, j) with i less than j |
| Goal | Compute this sum without explicitly forming and comparing every one of the n choose 2 pairs |
| Constraints | 1 <= nums.length <= 10000, 0 <= nums[i] <= 1000000000, so up to 10^8 pairs would exist if formed directly |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A sum over every pair (i, j) | Pairwise-sum problems often decompose per bit position or per independent contribution, avoiding O(n^2) pair enumeration |
| Hamming distance is a count of differing bits | Per-bit contribution: count how many numbers have each bit set versus unset |
| n can be up to 10000 | O(n^2) pairs is too slow; a fixed 32-bit-position scan (O(32n)) is the target |

---

## 3. Understand the Problem

Given an integer array **nums**, return the sum of the Hamming distances between every pair of numbers in the array.

> **Analogy: Total Mismatches Across Every Pair in a Group Photo Lineup**
> 
> Like comparing every possible pair of people in a lineup, each holding up a row of on-off flags, and summing up the total number of mismatched flags across every single pair compared.

![](../images/total-hamming-distance/1784710955941-299893399.png)

*Sum the Hamming distance between every possible pair of numbers in the array*

---

## 4. Understand with Examples

### Example: nums = [4, 14, 2]

| Pair | Hamming distance | Why |
|---|---|---|
| 4 and 14 | 2 | 4 is 100 and 14 is 1110 in binary; they differ in exactly 2 bit positions |
| 4 and 2 | 2 | 4 is 100 and 2 is 010 in binary; they differ in exactly 2 bit positions |
| 14 and 2 | 2 | 14 is 1110 and 2 is 0010 in binary; they differ in exactly 2 bit positions |
| Answer | 2 + 2 + 2 = 6 | Summing every pair's individual Hamming distance gives the total |

### Example: nums = [1, 3]

| Pair | Hamming distance | Why |
|---|---|---|
| 1 (01) and 3 (11) | 1 | Only the second bit differs (0 versus 1); the first bit already matches (1 and 1) |
| Answer | 1 | Only one pair exists, so the total equals that single pair's own Hamming distance |

### Edge case: a single element array

With only one number and no pair to compare it against, the total Hamming distance is **0**.

---

## 5. How Should We Think?

Before jumping to comparing every pair directly, notice that Hamming distance itself is already a sum over independent bit positions, and independent components can often be counted separately instead of tracked jointly.

> 💡 **Building the Intuition**
> 
> Observation 1: The Hamming distance between two numbers is the count of bit positions where they differ, itself already a sum across 32 independent positions for that one pair.  
>   
> Observation 2: Summing that over every pair of numbers is a sum over pairs of a sum over bit positions, and sums can always be reordered: swap the two loops so the outer loop runs over bit positions and the inner loop runs over the numbers.  
>   
> Observation 3: At one fixed bit position, every number in the array has that bit either set or unset. A pair contributes exactly 1 to the total distance at that position only when one number has it set and the other has it unset.  
>   
> Observation 4: If c numbers have a bit set and (n minus c) numbers have it unset at a given position, the number of set/unset pairs at that position is exactly c times (n minus c), computable without ever enumerating a single pair.  
>   
> Whenever a problem asks to sum a bitwise quantity over every pair, reorder the sum: go bit by bit, count how many numbers have that bit set, and multiply the set-count by the unset-count.

This is the same "swap the order of summation" trick that turns many O(n squared) pairwise-sum problems into O(32n) ones, whenever the per-pair quantity decomposes cleanly across independent bit positions.

---

## 6. Brute Force Solution

Check every pair of numbers directly, computing their individual Hamming distance via XOR and a bit count, and sum all of these pairwise distances.

### Step by step algorithm

- For every pair of indices i and j with i less than j, compute nums[i] XOR nums[j].
- Count the set bits in that XOR result.
- Add that count to a running total.

**python**

```python
def total_hamming_distance(nums):
    def count_bits(x):
        count = 0
        while x:
            x &= (x - 1)
            count += 1
        return count

    total = 0
    n = len(nums)
    for i in range(n):                                        # every pair of numbers is checked directly
        for j in range(i + 1, n):
            total += count_bits(nums[i] ^ nums[j])
    return total


if __name__ == "__main__":
    print(total_hamming_distance([4, 14, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int totalHammingDistance(int[] nums) {
        int total = 0;
        int n = nums.length;
        for (int i = 0; i < n; i++) {                               // every pair of numbers is checked directly
            for (int j = i + 1; j < n; j++) {
                total += Integer.bitCount(nums[i] ^ nums[j]);
            }
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.totalHammingDistance(new int[]{4, 14, 2}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int totalHammingDistance(vector<int>& nums) {
    int total = 0;
    int n = (int)nums.size();
    for (int i = 0; i < n; i++) {                                // every pair of numbers is checked directly
        for (int j = i + 1; j < n; j++) {
            total += __builtin_popcount(nums[i] ^ nums[j]);
        }
    }
    return total;
}

int main() {
    vector<int> nums = {4, 14, 2};
    cout << totalHammingDistance(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- count_bits repeatedly clears the lowest set bit with x &= (x - 1) instead of checking all 32 positions one by one, so it only loops as many times as there are set bits in the XOR result.
- The inner loop starts at j = i + 1, not j = 0, so each unordered pair (i, j) with i less than j is counted exactly once instead of twice.
- nums[i] XOR nums[j] is computed fresh for every pair, since a differing bit at any position produces a 1 in the XOR result, making a direct bit count of that XOR exactly the pair's Hamming distance.

---

## 7. Analyze the Brute Force

Every pair's Hamming distance is directly computed and summed, so the total is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared times 32), checking every pair and counting bits in each XOR result.  
> **Space:** O(1) extra, no additional structure is used.

**Limitation:** checking every pair explicitly is far more work than necessary, since each bit position across the whole array can be analyzed independently and combined mathematically without ever forming an explicit pair.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force computes n choose 2 pairwise XORs, and each XOR needs its own bit count, work that grows quadratically in n. But look at what a single bit position across the whole array actually determines: every number is either a 0 or a 1 there, nothing more. Two numbers differ at that bit exactly when one is 0 and the other is 1 there, regardless of what any other bit position holds. That means the contribution of one bit position to the grand total depends only on how many numbers have a 0 there and how many have a 1 there, not on which specific numbers they are or how they pair up. Counting c ones and (n minus c) zeros at a position and multiplying them gives the exact number of pairs that differ at that position, collapsing an O(n) pairwise scan for that one bit into one O(n) counting pass, run once per bit position instead of once per pair.

Consider each of the 32 bit positions independently. At a given bit position, count how many numbers in the array have that bit set (call it c) and how many have it unset (n minus c). Every pair consisting of one number with the bit set and one without it contributes exactly one differing bit at that position, so the number of pairs differing at that position is exactly c times (n minus c). Summing this product across all 32 bit positions gives the total Hamming distance directly, with no pair ever explicitly formed.

---

## 9. Optimized Solution

For each bit position, count how many numbers have it set, and multiply by how many do not.

### Dry run for nums = [4, 14, 2] (binary 100, 1110, 010)

| Bit position | Count set | Count unset | Contribution | Why |
|---|---|---|---|---|
| bit 0 | 0 | 3 | 0 | No number has bit 0 set (4 = 100, 14 = 1110, 2 = 010 all have 0 in the ones place), so there is nothing to pair against |
| bit 1 | 2 (14 and 2) | 1 | 2 | 2 numbers have bit 1 set and 1 does not, giving 2 times 1 equals 2 differing pairs at this position |
| bit 2 | 2 (4 and 14) | 1 | 2 | 2 numbers have bit 2 set and 1 does not, giving 2 times 1 equals 2 differing pairs at this position |
| bit 3 | 1 (14) | 2 | 2 | 1 number has bit 3 set and 2 do not, giving 1 times 2 equals 2 differing pairs at this position |
| Total | - | - | 0 + 2 + 2 + 2 = 6 | Summing every bit position's contribution gives the same total Hamming distance as the brute force |

![](../images/total-hamming-distance/1784710957511-466114193.png)

*Optimized: for each bit position, multiply the count of set bits by the count of unset bits*

**python**

```python
def total_hamming_distance(nums):
    n = len(nums)
    total = 0
    for bit in range(32):
        set_count = 0
        for num in nums:
            if num & (1 << bit):
                set_count += 1                                       # how many numbers have this bit set
        total += set_count * (n - set_count)                           # every set/unset pair differs here
    return total


if __name__ == "__main__":
    print(total_hamming_distance([4, 14, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int totalHammingDistance(int[] nums) {
        int n = nums.length;
        int total = 0;
        for (int bit = 0; bit < 32; bit++) {
            int setCount = 0;
            for (int num : nums) {
                if ((num & (1 << bit)) != 0) setCount++;                    // how many numbers have this bit set
            }
            total += setCount * (n - setCount);                                // every set/unset pair differs here
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.totalHammingDistance(new int[]{4, 14, 2}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int totalHammingDistance(vector<int>& nums) {
    int n = (int)nums.size();
    int total = 0;
    for (int bit = 0; bit < 32; bit++) {
        int setCount = 0;
        for (int num : nums) {
            if (num & (1 << bit)) setCount++;                             // how many numbers have this bit set
        }
        total += setCount * (n - setCount);                                  // every set/unset pair differs here
    }
    return total;
}

int main() {
    vector<int> nums = {4, 14, 2};
    cout << totalHammingDistance(nums) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(32 times n), a fixed 32 passes over the array instead of a quadratic number of pairs.  
> **Space:** O(1) extra, only a counter per bit position is kept.

### Why This Works

Reordering the double sum, from summing over pairs then over bits, to summing over bits then over pairs, is valid because addition is commutative and associative, so grouping the exact same set of terms differently never changes the total. At a fixed bit position, only the count of 1s and 0s matters, since any specific 1 paired with any specific 0 contributes exactly one differing bit, independent of every other bit position.

| Quantity | Meaning |
|---|---|
| set_count | How many numbers have the current bit set to 1 |
| n - set_count | How many numbers have the current bit set to 0 |
| set_count * (n - set_count) | The exact number of pairs that differ at this one bit position |

### Code walkthrough

- The outer loop runs bit from 0 to 31, covering every bit position a 32-bit integer can have.
- The inner loop scans every number in nums once per bit position, checking num & (1 << bit) to test whether that specific bit is set.
- set_count accumulates how many numbers have the current bit set; the numbers that do not are simply n minus set_count, without needing a second pass.
- total += set_count * (n - set_count) adds this bit position's exact pairwise contribution before moving on to the next bit position.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (pairwise XOR + bit count) | O(n squared) | O(1) | Every pair is compared directly; roughly n squared over 2 pairs, each needing a bit count of up to 32 bits |
| Optimized (per bit position counting) | O(32n), effectively O(n) | O(1) | 32 passes over the array, one per bit position, replacing a quadratic pair count with a fixed linear-factor scan |

---

## 11. Key Takeaways

The key insight is decomposing a pairwise property, the Hamming distance between two numbers, into 32 independent, per bit position contributions that can each be computed with a simple count, avoiding ever forming an explicit pair, a pattern that generalizes to many "sum over all pairs" problems involving bits.

### Common mistakes

- Forgetting that the contribution at each bit position is the product of the set count and the unset count, not their sum: adding them would just give n back, discarding the actual pairing information.
- Recomputing the XOR and bit count for every pair directly instead of recognizing the bit position decomposition: this still passes correctness checks but times out on large inputs, since it never actually changes the O(n squared) complexity.
- Using a bit width smaller than the input values actually need (fewer than 32 bits): any set bit above the checked range is silently ignored, undercounting the true Hamming distance.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Single-element array | Trivially 0 pairs, so the total Hamming distance is 0 |
| All numbers identical | Every bit position has a set count or unset count of exactly 0, so every position contributes 0 to the total |

### Interview tips

- Explain the per bit position decomposition explicitly using the phrase "every 1 paired with every 0 contributes one differing pair", since that single sentence captures the entire optimization.

> **If The Interviewer Says This, Think This**
> 
> "Sum of a bitwise measure, such as Hamming distance, XOR, or AND, over every pair in an array" points toward decomposing by bit position: for each bit, count how many numbers have it set versus unset, and combine those counts instead of forming pairs.

### Interview Follow-up Questions

- What if the array could contain negative numbers stored as two's complement? The same per-bit counting still works, since two's complement numbers still have a fixed, well-defined bit pattern at every bit position.
- Can you compute the sum of nums[i] AND nums[j] over every pair using a similar trick? Yes: at each bit position, a pair contributes 2 to the power of that bit only when both numbers have that bit set, so count the set bits, choose 2 of them, multiply by 2 to the power of the bit, and sum over all positions.
- How would you handle a huge stream of numbers where pair sums must be answered incrementally? Maintain a running set_count per bit position and add the new number's contribution against the existing counts before updating them.

### Pattern Connections

- Same per-bit independent contribution idea as counting subsets with XOR properties, or computing the sum of AND or OR over all pairs in an array.
- Same "swap the order of summation" trick used broadly in combinatorics and dynamic programming problems, where a pairwise or global sum can be reorganized around one shared dimension, here bit position, instead of one shared index, here the pair.

> **Complexity Summary**
> 
> Brute force: O(n squared times 32) time, O(1) space.  
> Optimized (per bit position counting): O(32 times n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Per-bit-position decomposition of a pairwise sum
- **Core Idea:** Reorder the summation from "sum over pairs" to "sum over bit positions", then count set versus unset numbers at each position
- **Time:** O(32n), effectively O(n)
- **Space:** O(1) extra for both the brute force and optimized approaches
- **Most Important Observation:** A pairwise bitwise sum can be decomposed into independent per-bit-position counts, avoiding explicit pair enumeration entirely
- **Interview Difficulty:** Medium
- **One-line memory trick:** One bit at a time: count the 1s, count the 0s, multiply

---

# Practice in the code editor

## Problem

The Hamming distance between two integers is the number of positions at which the corresponding bits are different.

Given an integer array nums, return the sum of Hamming distances between all the pairs of the integers in nums.

Every unordered pair of indices (i, j) with i < j is counted exactly once. Two equal values have a Hamming distance of 0, and an array with a single element has a total of 0 because it contains no pairs.

Input format: the first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by single spaces.

Output format: print a single integer, the total Hamming distance over all pairs.

## Examples

**Example 1**

```
Input:  nums = [4,14,2]
Output: 6
```

In binary, 4 is 0100, 14 is 1110 and 2 is 0010 (just showing the four bits relevant in this case). The answer is HammingDistance(4, 14) + HammingDistance(4, 2) + HammingDistance(14, 2) = 2 + 2 + 2 = 6.
**Example 2**

```
Input:  nums = [4,14,4]
Output: 4
```

HammingDistance(4, 14) = 2, HammingDistance(4, 4) = 0 and HammingDistance(14, 4) = 2, for a total of 4.
**Example 3**

```
Input:  nums = [1]
Output: 0
```

A single number forms no pairs, so the total is 0.

## Constraints

- `1 <= nums.length <= 10^4`
- `0 <= nums[i] <= 10^9`
- `The answer for the given input will fit in a 32-bit integer`

## Hints

<details><summary>Hint 1</summary>

Computing every pair's Hamming distance directly works but examines the same bit positions across many overlapping pairs redundantly.

</details>

<details><summary>Hint 2</summary>

Consider one bit position at a time, independently of the others: if c of the n numbers have a 1 at that position, the remaining (n - c) have a 0 there.

</details>

<details><summary>Hint 3</summary>

Every 1-valued number at that bit position contributes exactly 1 to the Hamming distance with every 0-valued number at that same position, and no contribution with other 1-valued numbers; so that single bit position contributes c * (n - c) to the total answer, summed independently across all 32 bit positions.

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
    // Print the sum of Hamming distances between every pair of numbers in nums.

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
        // Print the sum of Hamming distances between every pair of numbers in nums.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the sum of Hamming distances between every pair of numbers in nums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the sum of Hamming distances between every pair of numbers in nums.

```

## Sample test cases

**Test 1**

Input:

```
3
4 14 2
```

Expected output:

```
6
```
**Test 2**

Input:

```
3
4 14 4
```

Expected output:

```
4
```

