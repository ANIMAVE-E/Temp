# Ugly Number II

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: math, dynamic programming, heap, pointers · Category: Maths Geometry

> Brute force to optimized: testing every integer for ugliness versus building the ugly sequence in order with three pointers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/ugly-number-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/ugly-number-ii

## 1. Problem Statement

**Problem Summary:** Return the nth positive integer whose only prime factors are 2, 3 and 5, counting 1 as the first one.

| Aspect | Detail |
|---|---|
| Input | An integer n with 1 <= n <= 1690 |
| Output | The nth ugly number |
| Key Insight | Each ugly number is a smaller ugly number times 2, 3 or 5, so merge three sorted streams |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Prime factors limited to 2, 3 and 5" | Numbers built only by multiplying by a fixed set |
| "Return the nth" in sorted order | Generate the sequence in order instead of testing each integer |
| Three ways to extend a number | Three pointers merging three sorted lists |

---

## 3. Understand the Problem

Write the ugly numbers in increasing order: 1, 2, 3, 4, 5, 6, 8, 9, 10, 12, ... Every one of them after 1 can be written as 2 * u, 3 * u or 5 * u where u is a smaller ugly number. So the whole sequence is the sorted union of three lists: the ugly numbers times 2, times 3 and times 5. Merging three sorted lists only needs one pointer per list.

> **Analogy: Three Conveyor Belts**
> 
> Three belts carry boxes labelled with the ugly list times 2, times 3 and times 5, each already sorted. You always take the smallest box at the front of the three belts. If two belts show the same label, you take it once and move both belts forward.

---

## 4. Understand with Examples

### Example: n = 10

The merge produces 1, 2, 3, 4, 5, 6, 8, 9, 10, 12. The value 6 appears as 3 * 2 and as 2 * 3, but it is added only once. The 10th value is 12.

### Example: n = 1

The first ugly number is 1 itself, so the answer is 1 without any merging.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If x is ugly, then 2x, 3x and 5x are ugly too.  
>   
> Observation 2: Every ugly number greater than 1 is 2, 3 or 5 times a smaller ugly number, so nothing is missed if we only multiply ugly numbers.  
>   
> Observation 3: The lists ugly * 2, ugly * 3 and ugly * 5 are each sorted, so the next ugly number is the smallest of their current fronts.

So instead of scanning billions of integers, we can produce exactly n numbers, each in constant time.

---

## 6. Brute Force Solution

Count upward from 1. For each integer, divide out every factor 2, 3 and 5. If what remains is 1, the number is ugly and we count it. Stop when the count reaches n.

**python**

```python
def nth_ugly_number(n):
    count, x = 0, 0
    while count < n:
        x += 1
        y = x
        for p in (2, 3, 5):
            while y % p == 0:
                y //= p
        if y == 1:
            count += 1
    return x
```

**java**

```java
class Solution {
    private boolean isUgly(int x) {
        for (int p : new int[]{2, 3, 5}) {
            while (x % p == 0) x /= p;
        }
        return x == 1;
    }

    public int nthUglyNumber(int n) {
        int count = 0, x = 0;
        while (count < n) {
            x++;
            if (isUgly(x)) count++;
        }
        return x;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    bool isUgly(int x) {
        for (int p : {2, 3, 5}) {
            while (x % p == 0) x /= p;
        }
        return x == 1;
    }
public:
    int nthUglyNumber(int n) {
        int count = 0, x = 0;
        while (count < n) {
            x++;
            if (isUgly(x)) count++;
        }
        return x;
    }
};
```

### Why the code is written this way

- Dividing out 2, 3 and 5 leaves 1 exactly when no other prime divides the number.
- Counting upward visits integers in increasing order, so the nth ugly number found is the answer.
- It reuses the Ugly Number check, which makes it obviously correct.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(V log V), where V is the answer. For n = 1690 the answer is 2123366400, so the loop runs over two billion times.  
> **Space:** O(1).

**Limitation:** ugly numbers become very rare, so almost all of the work is spent on numbers that are not ugly and the loop times out for large n.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Stop testing numbers and start building them. Keep the array ugly with ugly[0] = 1 and three pointers i2, i3 and i5, all at 0. The next ugly number is the minimum of ugly[i2] * 2, ugly[i3] * 3 and ugly[i5] * 5. Append it, then move forward every pointer whose candidate equals it. Moving all matching pointers is what removes duplicates such as 6 = 2 * 3 = 3 * 2.

Three pointers merge the three sorted streams in O(n) time and O(n) space.

---

## 9. Optimized Solution

### Dry run for n = 10

| k | ugly[i2] * 2 | ugly[i3] * 3 | ugly[i5] * 5 | ugly[k] | Pointers moved |
|---|---|---|---|---|---|
| 1 | 2 | 3 | 5 | 2 | i2 |
| 2 | 4 | 3 | 5 | 3 | i3 |
| 3 | 4 | 6 | 5 | 4 | i2 |
| 4 | 6 | 6 | 5 | 5 | i5 |
| 5 | 6 | 6 | 10 | 6 | i2, i3 |
| 6 | 8 | 9 | 10 | 8 | i2 |
| 7 | 10 | 9 | 10 | 9 | i3 |
| 8 | 10 | 12 | 10 | 10 | i2, i5 |
| 9 | 12 | 12 | 15 | 12 | i2, i3 |

**python**

```python
def nth_ugly_number(n):
    ugly = [1] * n
    i2 = i3 = i5 = 0
    for k in range(1, n):
        a, b, c = ugly[i2] * 2, ugly[i3] * 3, ugly[i5] * 5
        ugly[k] = min(a, b, c)
        if ugly[k] == a:
            i2 += 1
        if ugly[k] == b:
            i3 += 1
        if ugly[k] == c:
            i5 += 1
    return ugly[n - 1]
```

**java**

```java
class Solution {
    public int nthUglyNumber(int n) {
        int[] ugly = new int[n];
        ugly[0] = 1;
        int i2 = 0, i3 = 0, i5 = 0;
        for (int k = 1; k < n; k++) {
            int a = ugly[i2] * 2, b = ugly[i3] * 3, c = ugly[i5] * 5;
            ugly[k] = Math.min(a, Math.min(b, c));
            if (ugly[k] == a) i2++;
            if (ugly[k] == b) i3++;
            if (ugly[k] == c) i5++;
        }
        return ugly[n - 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int nthUglyNumber(int n) {
        vector<int> ugly(n, 1);
        int i2 = 0, i3 = 0, i5 = 0;
        for (int k = 1; k < n; k++) {
            int a = ugly[i2] * 2, b = ugly[i3] * 3, c = ugly[i5] * 5;
            ugly[k] = min({a, b, c});
            if (ugly[k] == a) i2++;
            if (ugly[k] == b) i3++;
            if (ugly[k] == c) i5++;
        }
        return ugly[n - 1];
    }
};
```

### Why This Works

Pointer i2 always points at the smallest ugly number whose double has not been used yet, and the same holds for i3 and i5. So the three candidates are the fronts of the three sorted streams, and their minimum is the next ugly number. Because every pointer that hits the minimum moves forward, each value is added exactly once. For n up to 1690 every candidate stays within a 32 bit int.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the ugly array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Test every integer | O(V log V), V = answer | O(1) | Times out for large n. |
| Min heap with a seen set | O(n log n) | O(n) | Works, but slower and heavier. |
| Three pointers | O(n) | O(n) | Recommended. |

---

## 11. Key Takeaways

When a sequence is closed under multiplying by a few fixed factors, build it in order by merging the multiplied streams, one pointer per factor.

### Common Mistakes

- Using else if when moving pointers, which adds duplicates like 6 twice.
- Forgetting that 1 is the first ugly number.
- Returning ugly[n] instead of ugly[n - 1] with a 0 based array.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The answer is 1. |
| Duplicate candidates such as 6, 10, 12 | Move every pointer that matches, so the value is stored once. |
| n = 1690 | The answer is 2123366400, which still fits in a 32 bit int. |

### Interview Tips

Explain the duplicate rule out loud with the value 6. It shows the interviewer you understand why several pointers can move in one step.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now the allowed primes are given as an array"**, think: Super Ugly Number, the same merge with one pointer per prime.

### Interview Follow-up Questions

- How would you generalise this to any list of primes?
- How would you solve it with a min heap and a set, and what does that cost?
- How would you find the nth number divisible by a, b or c instead (Ugly Number III)?

### Pattern Connections

- Ugly Number (test a single number).
- Super Ugly Number (k pointers).
- Merge k Sorted Lists (the same merge idea with a heap).

> **Complexity Summary**
> 
> Testing every integer is linear in the size of the answer, which is billions; the three pointer merge is linear in n.

---

## 12. Final Summary

- **Pattern:** generate in order by merging sorted streams.
- **Step 1:** ugly[0] = 1, pointers i2 = i3 = i5 = 0.
- **Step 2:** next = min(ugly[i2] * 2, ugly[i3] * 3, ugly[i5] * 5) and move every matching pointer.
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

An ugly number is a positive integer whose prime factors are limited to 2, 3, and 5.

Given an integer n, return the nth ugly number.

The sequence of ugly numbers starts 1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 15, ... The number 1 counts as the first ugly number because it has no prime factors at all. Numbers such as 7, 11, 14 or 21 are not ugly because they have a prime factor other than 2, 3 and 5.

Input format: a single line with the integer n.

Output format: print the nth ugly number.

## Examples

**Example 1**

```
Input:  n = 10
Output: 12
```

[1, 2, 3, 4, 5, 6, 8, 9, 10, 12] is the sequence of the first 10 ugly numbers.
**Example 2**

```
Input:  n = 1
Output: 1
```

1 has no prime factors, therefore all of its prime factors are limited to 2, 3, and 5.

## Constraints

- `1 <= n <= 1690`

## Hints

<details><summary>Hint 1</summary>

Checking every integer works, but most numbers are not ugly. Try to generate only the ugly numbers.

</details>

<details><summary>Hint 2</summary>

Every ugly number except 1 is a smaller ugly number multiplied by 2, 3 or 5.

</details>

<details><summary>Hint 3</summary>

Merge the three sorted streams ugly * 2, ugly * 3 and ugly * 5 with three pointers, and advance every pointer whose value equals the chosen minimum.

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
10
```

Expected output:

```
12
```
**Test 2**

Input:

```
1
```

Expected output:

```
1
```

