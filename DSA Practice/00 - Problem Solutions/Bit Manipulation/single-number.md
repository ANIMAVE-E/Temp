# Single Number

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: bit-manipulation, hash-table · Category: Bit Manipulation

> Brute force to optimized: counting every value versus a hash map versus XOR cancellation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/single-number  
Code editor: https://algorithmxlr8.io/solve-dsa/single-number

## 1. Problem Statement

**Problem Summary:** Given a non empty array of integers where every element appears exactly twice except for one element which appears only once, find that single element.

![](../images/single-number/1784813612689-101261545.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the one value in an array that appears exactly once while every other value appears exactly twice. |
| Input | nums, an array of integers. |
| Output | A single integer, the value that appears only once. |
| Constraints | 1 <= nums.length <= 30000, every element appears exactly twice except for one which appears exactly once. |
| Requirements | No extra data structure should be used in the ideal solution, and the array itself does not need to stay in its original order. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | XOR cancellation, exploiting the fact that a value XORed with itself is 0 and a value XORed with 0 is unchanged. |
| Difficulty | Beginner |
| Tags | Bit Manipulation, Hash Table |
| Interview Focus | Recognizing when a "paired except one" structure is a signal to reach for XOR instead of counting. |

---

## 3. Understand the Problem

Given a non empty array of integers **nums** where every element appears exactly twice except for one element which appears only once, find that single element.

> **Analogy: The One Unpaired Sock in a Laundry Basket**
> 
> Like sorting a basket of socks where every sock has a matching partner except for exactly one lone sock, and the goal is to identify that one unpaired sock without pairing up every sock by hand.

![](../images/single-number/1784710517824-446028695.png)

*Every value appears twice except one, which needs to be found*

---

## 4. Understand with Examples

### Example: nums = [2, 2, 1]

| Step | Result | Why |
|---|---|---|
| 2 appears twice, 1 appears once | 1 is the lone value | only one value in the array has a count different from 2 |
| Answer | 1 | the value whose count is exactly 1 |

### Example: nums = [4, 1, 2, 1, 2]

| Step | Result | Why |
|---|---|---|
| 1 and 2 each appear twice, 4 appears once | 4 is the lone value | checking every value's count shows only 4 occurs a single time |
| Answer | 4 | the value whose count is exactly 1 |

### Edge case: nums = [1]

With a single element and nothing to pair it with, that element is trivially the answer, **1**.

---

## 5. How Should We Think?

It helps to ask whether the guaranteed "everything paired except one" structure of this problem hints at a trick beyond simply counting.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force rescans the entire array once for every single element just to find that element's own count, redoing the same comparisons over and over.  
>   
> Observation 2: A hash map fixes the repeated rescanning by tallying every value's count in a single pass, but it still needs O(n) extra space to store those counts.  
>   
> Observation 3: The problem guarantees every value appears exactly twice except one, and XOR has two properties tailor made for this: a value XORed with itself is 0, and a value XORed with 0 leaves it unchanged; XORing every element together, in any order, cancels every paired value down to 0 and leaves only the lone value behind.  
>   
> Observation 4: Tracing nums = [4,1,2,1,2] confirms it, XORing 4, 1, 2, 1, 2 together in order cancels the two 1s and the two 2s completely, leaving exactly 4, the answer, using nothing but a single running integer.

Recognizing that "paired except one" is precisely the structure XOR cancellation was made for is what turns a counting problem into a single pass, constant space one.

---

## 6. Brute Force Solution

For every value, count how many times it appears by scanning the whole array, and return the value whose count is exactly 1.

### Step by step algorithm

- For every index i, count how many times nums[i] appears across the entire array.
- If that count is 1, return nums[i].

**python**

```python
def single_number(nums):
    for i in range(len(nums)):
        count = 0
        for num in nums:                                        # rescans the whole array for every element
            if num == nums[i]:
                count += 1
        if count == 1:
            return nums[i]
    return -1


if __name__ == "__main__":
    nums = [4, 1, 2, 1, 2]
    print(single_number(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int singleNumber(int[] nums) {
        for (int i = 0; i < nums.length; i++) {
            int count = 0;
            for (int num : nums) {                                     // rescans the whole array for every element
                if (num == nums[i]) count++;
            }
            if (count == 1) return nums[i];
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] nums = {4, 1, 2, 1, 2};
        Main solution = new Main();
        System.out.println(solution.singleNumber(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int singleNumber(vector<int>& nums) {
    for (int i = 0; i < (int)nums.size(); i++) {
        int count = 0;
        for (int num : nums) {                                      // rescans the whole array for every element
            if (num == nums[i]) count++;
        }
        if (count == 1) return nums[i];
    }
    return -1;
}

int main() {
    vector<int> nums = {4, 1, 2, 1, 2};
    cout << singleNumber(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- Every element is treated as its own query, rescanning the full array to count its occurrences, since there is no memory of counts already computed.
- The moment a count of exactly 1 is found, the function returns immediately rather than finishing every remaining index.

---

## 7. Analyze the Brute Force

Every value's true count is directly computed, so the one value appearing only once is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), rescanning the whole array for every element.  
> **Space:** O(1), no extra data structure is used.

**Limitation:** the same counts get recomputed repeatedly whenever a paired value is revisited, instead of being counted just once per distinct value.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it rescans the entire array once per element, recomputing the same counts repeatedly for every paired value.  
>   
> What a hash map fixes: tallying every value's count in a single pass eliminates all the repeated rescanning, at the cost of O(n) extra space.  
>   
> What the "paired except one" guarantee enables beyond that: since every value except one appears an even number of times (exactly twice), XOR, which cancels a value with itself back to 0, can eliminate every pair without ever storing a single count.  
>   
> The core idea: XOR every element together in one pass; every paired value cancels out completely, leaving only the lone value, with no extra data structure at all.

Count every value exactly once using a hash map from value to frequency, built in a single pass. Once every count is known, the value whose count equals 1 is the answer. Then notice that XOR offers an even better path: any value XORed with itself is 0, and any value XORed with 0 is unchanged, so XORing every element of the array together causes every paired value to cancel out completely, leaving only the single unpaired value behind.

---

## 9. Optimized Solution

Build a frequency map in one pass, then scan it for the value with a count of 1.

### Dry run for nums = [4, 1, 2, 1, 2]

| Value | Final count |
|---|---|
| 4 | 1 |
| 1 | 2 |
| 2 | 2 |

![](../images/single-number/1784710519840-271484776.png)

*Optimized: count every value once, then find the one with a count of 1*

**python**

```python
def single_number(nums):
    counts = {}
    for num in nums:
        counts[num] = counts.get(num, 0) + 1                     # tally how many times each value appears
    for value, count in counts.items():
        if count == 1:
            return value
    return -1


if __name__ == "__main__":
    nums = [4, 1, 2, 1, 2]
    print(single_number(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int singleNumber(int[] nums) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int num : nums) {
            counts.put(num, counts.getOrDefault(num, 0) + 1);           // tally how many times each value appears
        }
        for (Map.Entry<Integer, Integer> entry : counts.entrySet()) {
            if (entry.getValue() == 1) return entry.getKey();
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] nums = {4, 1, 2, 1, 2};
        Main solution = new Main();
        System.out.println(solution.singleNumber(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int singleNumber(vector<int>& nums) {
    unordered_map<int, int> counts;
    for (int num : nums) counts[num]++;                             // tally how many times each value appears
    for (auto& entry : counts) {
        if (entry.second == 1) return entry.first;
    }
    return -1;
}

int main() {
    vector<int> nums = {4, 1, 2, 1, 2};
    cout << singleNumber(nums) << endl;
    return 0;
}
```

### Why This Works

Every value's true final count is captured in the map after a single pass, so scanning the map for the one entry whose count is 1 is guaranteed to find the correct lone value.

| Case | What Happens | Result |
|---|---|---|
| A value's final tallied count is 2 | It is skipped while scanning the map | Correctly excluded since it is a paired value |
| A value's final tallied count is 1 | It is returned as soon as found | Correctly identified as the lone unpaired value |

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to count, one pass over the distinct values.  
> **Space:** O(n), for the frequency map in the worst case.

### Code walkthrough

- A single pass builds the frequency map, incrementing each value's tally as it is seen.
- A second pass over the map, not the original array, is enough to locate the one entry whose count is exactly 1.

---

## 10. Further Optimization: XOR Cancellation

XOR has two properties that make this problem elegant: any value XORed with itself is 0, and any value XORed with 0 is unchanged. XORing every element of the array together, in any order, causes every paired value to cancel out completely (since it appears exactly twice), leaving only the single unpaired value behind, with no extra data structure at all.

### Dry run for nums = [4, 1, 2, 1, 2]

| Step | Running XOR |
|---|---|
| Start at 0 | 0 |
| XOR with 4 | 4 |
| XOR with 1 | 4 XOR 1 |
| XOR with 2 | 4 XOR 1 XOR 2 |
| XOR with 1 again (cancels the earlier 1) | 4 XOR 2 |
| XOR with 2 again (cancels the earlier 2) | 4 |

![](../images/single-number/1784710522026-7707740.png)

*Further optimization: XOR every value together, every pair cancels, the lone value remains*

**python**

```python
def single_number(nums):
    result = 0
    for num in nums:
        result ^= num                                            # every paired value cancels itself out
    return result


if __name__ == "__main__":
    nums = [4, 1, 2, 1, 2]
    print(single_number(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int singleNumber(int[] nums) {
        int result = 0;
        for (int num : nums) {
            result ^= num;                                              // every paired value cancels itself out
        }
        return result;
    }

    public static void main(String[] args) {
        int[] nums = {4, 1, 2, 1, 2};
        Main solution = new Main();
        System.out.println(solution.singleNumber(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int singleNumber(vector<int>& nums) {
    int result = 0;
    for (int num : nums) {
        result ^= num;                                                // every paired value cancels itself out
    }
    return result;
}

int main() {
    vector<int> nums = {4, 1, 2, 1, 2};
    cout << singleNumber(nums) << endl;
    return 0;
}
```

### Code walkthrough

- The running result starts at 0, XOR's identity value, so the very first element passes through unchanged.
- Every element is XORed into the running result exactly once, in whatever order they appear, since XOR is commutative and associative and never depends on ordering.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant work per element.  
> **Space:** O(1), only one running value is kept.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan per element) | O(n squared) | O(1) | Too slow, but a reasonable starting point to state out loud. |
| Optimized (hash map counting) | O(n) | O(n) | Correct and fast, but not the ideal answer once the pairing structure is noticed. |
| Further optimized (XOR cancellation) | O(n) | O(1) | The expected answer, exploiting the guaranteed pairing structure directly. |

---

## 12. Key Takeaways

This problem is the standard introduction to XOR cancellation, a pattern that reappears throughout bit manipulation problems whenever values are guaranteed to occur in pairs except for one exception.

### Common Mistakes

- Assuming XOR cancellation requires the paired values to be adjacent or in any particular order, when XOR is fully commutative and associative, so the order of processing never matters.
- Reaching for a hash map by default without considering that the guaranteed "everything paired except one" structure is exactly what makes the XOR trick possible.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single element array | Trivially its own answer, since XORing one value with the initial 0 leaves it unchanged. |
| Negative numbers | XOR handles them identically to positive numbers through their two's complement bit representation. |

### Interview Tips

Mention explicitly which two properties of XOR make this trick work (self cancellation and identity with 0), since stating this reasoning is what distinguishes genuine understanding from a memorized trick.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this without extra space"**, think: XOR cancellation instead of a hash map.  
> If the interviewer says **"does the order of processing matter"**, think: no, XOR is commutative and associative.  
> If the interviewer says **"what if values could appear three times instead of two"**, think: plain XOR cancellation no longer works, a different bit counting technique is needed instead.

### Interview Follow-up Questions

- What would you do if every value appeared three times instead of two, except for one lone value?
- What if there were exactly two lone values instead of one, each appearing only once?
- Why does the order in which elements are XORed together never affect the final result?
- How does XOR treat negative numbers compared to positive numbers?

### Pattern Connections

- Single Number II and Single Number III, direct variations of this exact XOR cancellation idea under different pairing guarantees.
- Missing Number, which also XORs a known range against the given array to isolate a single missing value.
- Any problem where a value is guaranteed to occur an even number of times except for one exception, a strong signal to try XOR before reaching for a hash map.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized: O(n) time, O(n) space.  
> Further optimized (XOR cancellation): O(n) time, O(1) space.

---

## 13. Final Summary

- **Pattern:** XOR cancellation, exploiting a guaranteed "paired except one" structure.
- **Core Idea:** XORing every element together cancels every paired value to 0, leaving only the single unpaired value behind.
- **Time:** O(n squared) for the brute force, O(n) for both the hash map and XOR approaches.
- **Space:** O(1) for the brute force, O(n) for the hash map, O(1) for XOR cancellation.
- **Most Important Observation:** a guaranteed pairing structure in the input is often a direct signal to reach for XOR instead of counting.
- **Interview Difficulty:** the brute force and hash map versions are easy to reach; producing the XOR insight unprompted is what separates a strong answer.
- **One line memory trick:** XOR everything together, pairs vanish, the lone value survives.

---

# Practice in the code editor

## Problem

Given a non-empty array of integers nums, every element appears twice except for one. Find that single one.

You must implement a solution with a linear runtime complexity and use only constant extra space.

Exactly one value occurs once and every other value occurs exactly twice, so the answer always exists and is unique. Values can be negative or zero, and the paired copies do not have to be next to each other.

Input format: The first line contains an integer n, the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the single element that appears only once.

## Examples

**Example 1**

```
Input:  nums = [2,2,1]
Output: 1
```

2 appears twice and 1 appears once, so the answer is 1.
**Example 2**

```
Input:  nums = [4,1,2,1,2]
Output: 4
```

1 and 2 each appear twice, while 4 appears only once.
**Example 3**

```
Input:  nums = [1]
Output: 1
```

The array has one element, which is the single one.

## Constraints

- `1 <= nums.length <= 3 * 10^4`
- `-3 * 10^4 <= nums[i] <= 3 * 10^4`
- `Each element in the array appears twice except for one element which appears only once`

## Hints

<details><summary>Hint 1</summary>

Using a hash map to count occurrences works, but there's a way to solve this using no extra space at all.

</details>

<details><summary>Hint 2</summary>

XOR-ing a number with itself always produces 0, and XOR-ing any number with 0 leaves it unchanged.

</details>

<details><summary>Hint 3</summary>

XOR every element of the array together in a single pass: every pair of duplicates cancels itself out to 0, leaving only the single unpaired element behind.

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
    // Print the single element that does not appear exactly twice.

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
        // Print the single element that does not appear exactly twice.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the single element that does not appear exactly twice.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the single element that does not appear exactly twice.

```

## Sample test cases

**Test 1**

Input:

```
3
2 2 1
```

Expected output:

```
1
```
**Test 2**

Input:

```
5
4 1 2 1 2
```

Expected output:

```
4
```
**Test 3**

Input:

```
1
1
```

Expected output:

```
1
```

