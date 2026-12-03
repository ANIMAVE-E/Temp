# Find Greatest Common Divisor of Array

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: math, number theory, arrays · Category: Maths Geometry

> Brute force to optimized: trying every divisor versus Euclid's algorithm.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-greatest-common-divisor-of-array  
Code editor: https://algorithmxlr8.io/solve-dsa/find-greatest-common-divisor-of-array

## 1. Problem Statement

**Problem Summary:** Return the greatest common divisor (GCD) of the smallest and the largest value in the array.

| Aspect | Detail |
|---|---|
| Input | An integer array nums |
| Output | gcd(min(nums), max(nums)) |
| Key Insight | Find min and max in one pass, then use Euclid's algorithm |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Greatest common divisor" | Euclid's algorithm |
| Only the smallest and largest values matter | One pass to find min and max |
| Small values | Even divisor scanning works, but Euclid is the standard tool |

---

## 3. Understand the Problem

Only two numbers in the array matter: the smallest and the largest. Everything else is ignored. Once we know them, the problem is to find the biggest number that divides both. Euclid's algorithm does this quickly by repeatedly replacing the pair (a, b) with (b, a % b).

> **Analogy: Cutting Two Ribbons**
> 
> You have two ribbons of lengths a and b and want to cut both into equal pieces of the longest possible length with nothing left over. Euclid's idea is to keep cutting the shorter ribbon out of the longer one; the length that finally fits exactly is the answer.

---

## 4. Understand with Examples

### Example: nums = [2,5,6,9,10]

min = 2, max = 10. gcd(10, 2) = gcd(2, 0) = 2.

### Example: nums = [7,5,6,8,3]

min = 3, max = 8. gcd(8, 3) = gcd(3, 2) = gcd(2, 1) = gcd(1, 0) = 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The GCD of a and b also divides a % b.  
>   
> Observation 2: So gcd(a, b) = gcd(b, a % b), and the numbers shrink quickly.  
>   
> Observation 3: When the second number reaches 0, the first one is the GCD.

Euclid's algorithm needs only O(log(min(a, b))) steps.

---

## 6. Brute Force Solution

Find the minimum and maximum. Then try every candidate d from the minimum down to 1 and return the first d that divides both numbers.

**python**

```python
def find_gcd(nums):
    lo, hi = min(nums), max(nums)
    for d in range(lo, 0, -1):
        if lo % d == 0 and hi % d == 0:
            return d
    return 1
```

**java**

```java
class Solution {
    public int findGCD(int[] nums) {
        int lo = Integer.MAX_VALUE, hi = Integer.MIN_VALUE;
        for (int x : nums) {
            lo = Math.min(lo, x);
            hi = Math.max(hi, x);
        }
        for (int d = lo; d >= 1; d--) {
            if (lo % d == 0 && hi % d == 0) return d;
        }
        return 1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int findGCD(vector<int>& nums) {
        int lo = *min_element(nums.begin(), nums.end());
        int hi = *max_element(nums.begin(), nums.end());
        for (int d = lo; d >= 1; d--) {
            if (lo % d == 0 && hi % d == 0) return d;
        }
        return 1;
    }
};
```

### Why the code is written this way

- The GCD can never be larger than the smaller number, so we start there.
- Counting down means the first common divisor we find is the greatest.
- 1 divides everything, so the loop always returns.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n + min) where min is the smallest value.  
> **Space:** O(1).

**Limitation:** for large values the divisor scan takes as many steps as the smaller number. Euclid's algorithm needs only a logarithmic number of steps.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Keep the single pass for min and max, and replace the divisor scan with Euclid's algorithm: while b != 0, set (a, b) = (b, a % b). Every two steps the larger number at least halves, so the loop is logarithmic.

Euclid's algorithm computes the GCD in O(log(min)) steps.

---

## 9. Optimized Solution

### Dry run for nums = [7,5,6,8,3]

| Step | a | b | a % b |
|---|---|---|---|
| start | 8 | 3 | 2 |
| 1 | 3 | 2 | 1 |
| 2 | 2 | 1 | 0 |
| 3 | 1 | 0 | stop, answer 1 |

**python**

```python
def find_gcd(nums):
    a, b = max(nums), min(nums)
    while b:
        a, b = b, a % b
    return a
```

**java**

```java
class Solution {
    public int findGCD(int[] nums) {
        int a = Integer.MIN_VALUE, b = Integer.MAX_VALUE;
        for (int x : nums) {
            a = Math.max(a, x);
            b = Math.min(b, x);
        }
        while (b != 0) {
            int t = a % b;
            a = b;
            b = t;
        }
        return a;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int findGCD(vector<int>& nums) {
        int a = *max_element(nums.begin(), nums.end());
        int b = *min_element(nums.begin(), nums.end());
        while (b != 0) {
            int t = a % b;
            a = b;
            b = t;
        }
        return a;
    }
};
```

### Why This Works

Any common divisor of a and b also divides a - q * b = a % b, and any common divisor of b and a % b also divides a. So the pair (a, b) and the pair (b, a % b) have exactly the same common divisors and the same GCD. The values shrink until b is 0, and gcd(a, 0) = a.

> **Time and Space Complexity**
> 
> **Time:** O(n + log(min)).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Scan divisors downwards | O(n + min) | O(1) | Fine for tiny values only. |
| Euclid's algorithm | O(n + log(min)) | O(1) | Recommended. |

---

## 11. Key Takeaways

Euclid's algorithm is the standard way to compute a GCD. Learn it once and reuse it for fractions, LCMs, slopes and string periods.

### Common Mistakes

- Computing the GCD of every element instead of only min and max.
- Swapping a and b incorrectly so the loop never ends.
- Forgetting that gcd(a, 0) = a.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| min equals max | The answer is that value. |
| min is 1 | The answer is 1. |
| max is a multiple of min | The answer is min. |

### Interview Tips

State Euclid's identity gcd(a, b) = gcd(b, a % b) before you code it. Most interviewers expect you to know it by heart.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now the GCD of the whole array"**, think: fold the array with gcd, g = gcd(g, x), and stop early when g becomes 1.

### Interview Follow-up Questions

- How would you compute the LCM of min and max without overflow?
- How would you find the GCD of all elements?
- How many steps can Euclid's algorithm take in the worst case (Fibonacci inputs)?

### Pattern Connections

- Greatest Common Divisor of Strings (GCD on lengths).
- X of a Kind in a Deck of Cards (GCD of counts).
- Max Points on a Line (reducing slopes with GCD).

> **Complexity Summary**
> 
> Scanning divisors is linear in the smaller value; Euclid's algorithm is logarithmic.

---

## 12. Final Summary

- **Pattern:** number theory, GCD.
- **Step 1:** find min and max.
- **Step 2:** gcd(a, b) = gcd(b, a % b).
- **Time:** O(n + log(min)); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given an integer array nums, return the greatest common divisor of the smallest number and largest number in nums.

The greatest common divisor of two numbers is the largest positive integer that evenly divides both numbers.

Input format: the first line is n. The second line has the n values of nums.

Output format: a single integer, the GCD of the smallest and the largest value.

## Examples

**Example 1**

```
Input:  nums = [2,5,6,9,10]
Output: 2
```

The smallest number in nums is 2 and the largest is 10. The greatest common divisor of 2 and 10 is 2.
**Example 2**

```
Input:  nums = [7,5,6,8,3]
Output: 1
```

The smallest number is 3 and the largest is 8. The greatest common divisor of 3 and 8 is 1.
**Example 3**

```
Input:  nums = [3,3]
Output: 3
```

The smallest and largest numbers are both 3, and their greatest common divisor is 3.

## Constraints

- `2 <= nums.length <= 1000`
- `1 <= nums[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

First find the minimum and the maximum in one pass.

</details>

<details><summary>Hint 2</summary>

Then compute gcd(min, max).

</details>

<details><summary>Hint 3</summary>

Euclid's algorithm: gcd(a, b) = gcd(b, a % b), and gcd(a, 0) = a.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
2 5 6 9 10
```

Expected output:

```
2
```
**Test 2**

Input:

```
5
7 5 6 8 3
```

Expected output:

```
1
```
**Test 3**

Input:

```
2
3 3
```

Expected output:

```
3
```

