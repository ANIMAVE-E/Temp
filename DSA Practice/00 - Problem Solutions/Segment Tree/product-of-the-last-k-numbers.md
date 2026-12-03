# Product of the Last K Numbers

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: prefix-sum, design · Category: Segment Tree

> Brute force to optimized: multiplying the last k numbers directly on every query versus a running prefix product answered with one division, reset on zero.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/product-of-the-last-k-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/product-of-the-last-k-numbers

## 1. Problem Statement

**Problem Summary:** Design a class that supports add(num), appending an integer to a running stream, and getProduct(k), returning the product of the last k numbers in the stream. It is guaranteed getProduct will never be called with k larger than the stream's current length.

![](../images/product-of-the-last-k-numbers/1785408242824-133817728.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of add(num) and getProduct(k) calls |
| Output | The result of every getProduct call |
| Goal | Answer getProduct quickly, without multiplying k numbers every single call |
| Constraints | 0 <= num <= 100; 1 <= k <= 40000 calls total |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A running PRODUCT over a growing stream needs fast range queries | Maintain a running prefix product, exactly like a prefix SUM, but with division for range queries |
| A zero anywhere in the last k numbers makes the product exactly 0 | Reset the prefix product tracking whenever a zero is added, since division cannot "skip over" a zero |

---

## 3. Understand the Problem

Maintain a growing stream of numbers, supporting fast queries for the product of the most recent k numbers added.

> **Analogy: Tracking a Running Financial Growth Multiplier**
> 
> Picture tracking a running multiplier representing cumulative growth over time (like compound interest factors), and needing to quickly answer "what was the combined growth over just the last k periods," without recomputing that combined growth from scratch each time.

![](../images/product-of-the-last-k-numbers/1785408245634-166769488.png)

*A zero anywhere in the window forces a product of 0; resetting avoids ever dividing by zero*

---

## 4. Understand with Examples

### Example: add(3), add(0), add(2), add(5), add(4)

getProduct(2) is 5 times 4 = 20; getProduct(3) is 2 times 5 times 4 = 40; getProduct(4) spans the 0, giving 0.

---

## 5. How Should We Think?

Before multiplying the last k numbers directly on every call, notice a running prefix PRODUCT (analogous to a prefix sum) lets any range product be computed with one division, as long as no zero is involved.

> 💡 **Building the Intuition**
> 
> Observation 1: A prefix sum lets any range sum be computed as one subtraction; a prefix PRODUCT similarly lets any range product be computed as one division, as long as no zero appears in that range.  
>   
> Observation 2: A zero added to the stream makes the product of any window spanning it exactly 0, and dividing by zero (or by a prefix product that is zero) is undefined, so the running prefix product breaks at that point.  
>   
> Observation 3: Resetting the prefix product list to start fresh right after a zero is added correctly handles this, since no later window can "see past" that zero anyway if its length keeps it within the reset segment; if a query's k exceeds the numbers added since the last zero, the answer must be 0.  
>   
> Observation 4: This makes every add() an O(1) append, and every getProduct(k) an O(1) division (or an immediate 0 if k reaches past the last reset).

This leads to maintaining a running prefix product list, resetting it whenever a zero is added, and answering getProduct(k) with one division (or 0 if k exceeds what has accumulated since the last reset).

---

## 6. Brute Force Solution

Store every number added in a plain list, and on getProduct(k), multiply the last k numbers directly.

### Step by step algorithm

- add(num): append num to a list.
- getProduct(k): multiply together the last k numbers in that list directly.

**python**

```python
class ProductOfNumbers:
    def __init__(self):
        self.nums = []

    def add(self, num):
        self.nums.append(num)

    def get_product(self, k):
        product = 1
        for x in self.nums[-k:]:               # multiply the last k numbers directly
            product *= x
        return product
```

**java**

```java
import java.util.*;

public class ProductOfNumbers {
    List<Integer> nums = new ArrayList<>();

    void add(int num) {
        nums.add(num);
    }

    int getProduct(int k) {
        long product = 1;
        for (int i = nums.size() - k; i < nums.size(); i++) {   // multiply the last k numbers directly
            product *= nums.get(i);
        }
        return (int) product;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class ProductOfNumbers {
public:
    vector<int> nums;

    void add(int num) {
        nums.push_back(num);
    }

    int getProduct(int k) {
        long long product = 1;
        for (int i = nums.size() - k; i < (int)nums.size(); i++) {   // multiply the last k numbers directly
            product *= nums[i];
        }
        return (int)product;
    }
};
```

### Why the code is written this way

- Every getProduct call re-multiplies exactly the requested range from scratch.
- With up to 40000 calls, and k potentially large each time, this repeats a lot of multiplication work.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) per add, O(k) per getProduct.  
> **Space:** O(n) for the stored numbers.

**Limitation:** if getProduct is called frequently with large k, repeatedly multiplying from scratch becomes the bottleneck; a running prefix product would make each query O(1).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why multiplying from scratch each time is unnecessary: a running prefix product lets any suffix product be computed as a single division, exactly like a prefix sum enables O(1) range sums.  
>   
> What breaks a running prefix product: a zero in the stream, since a prefix product hitting zero cannot be "divided back out" to recover values before it.  
>   
> How to handle a zero cleanly: reset the prefix product list to just [1] right after a zero is added, effectively starting a fresh segment; any getProduct(k) reaching back past this reset point must return 0, since a zero is definitely within that range.  
>   
> The core idea: maintain a prefix product list, resetting on zero, and answer getProduct(k) as the last prefix divided by the prefix from k steps back (or 0 if k reaches past the last reset).

Maintain a list of prefix products, starting with 1. On add(num), if num is 0, reset the list back to [1]; otherwise, append the last prefix times num. On getProduct(k), if k is at least the list's length, return 0 (a zero was reset within that range); otherwise, return the last prefix product divided by the prefix product k positions before it.

---

## 9. Optimized Solution

### Dry run for add(3), add(0), add(2), add(5), add(4)

| Call | Prefix product list |
|---|---|
| add(3) | [1, 3] |
| add(0) | [1] (reset) |
| add(2) | [1, 2] |
| add(5) | [1, 2, 10] |
| add(4) | [1, 2, 10, 40] |
| getProduct(2) | 40 / 2 = 20 |
| getProduct(3) | 40 / 1 = 40 |
| getProduct(4) | 4 >= list length (4), return 0 |

![](../images/product-of-the-last-k-numbers/1785408249485-410850485.png)

*Optimized flow: running prefix product, reset on zero, division for O(1) queries*

**python**

```python
class ProductOfNumbers:
    def __init__(self):
        self.prefix = [1]

    def add(self, num):
        if num == 0:
            self.prefix = [1]                # reset: a zero breaks any division-based query across it
        else:
            self.prefix.append(self.prefix[-1] * num)

    def get_product(self, k):
        n = len(self.prefix)
        if k >= n:
            return 0                          # the range reaches past the last reset (a zero)
        return self.prefix[-1] // self.prefix[n - 1 - k]
```

**java**

```java
import java.util.*;

public class ProductOfNumbers {
    List<Long> prefix = new ArrayList<>(List.of(1L));

    void add(int num) {
        if (num == 0) {
            prefix = new ArrayList<>(List.of(1L));   // reset: a zero breaks division-based queries across it
        } else {
            prefix.add(prefix.get(prefix.size() - 1) * num);
        }
    }

    int getProduct(int k) {
        int n = prefix.size();
        if (k >= n) return 0;                            // the range reaches past the last reset
        return (int) (prefix.get(n - 1) / prefix.get(n - 1 - k));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class ProductOfNumbers {
public:
    vector<long long> prefix = {1};

    void add(int num) {
        if (num == 0) {
            prefix = {1};                          // reset: a zero breaks division-based queries across it
        } else {
            prefix.push_back(prefix.back() * num);
        }
    }

    int getProduct(int k) {
        int n = prefix.size();
        if (k >= n) return 0;                         // the range reaches past the last reset
        return (int)(prefix.back() / prefix[n - 1 - k]);
    }
};
```

### Why This Works

As long as no zero lies within the queried window, dividing the latest prefix product by the prefix product from k steps back exactly cancels out everything before the window, leaving just the product of the last k numbers, in O(1). Resetting on a zero guarantees that if a query's k reaches back past that reset point, it necessarily spans the zero, and the answer is correctly 0 without any division needed.

> **Time and Space Complexity**
> 
> **Time:** O(1) per add and per getProduct.  
> **Space:** O(n) for the prefix product list.

---

## 10. Complexity Comparison

| Solution | add | getProduct | Interview Recommendation |
|---|---|---|---|
| Brute force (plain list) | O(1) | O(k) | Fine only if getProduct is rare or k stays small. |
| Optimized (prefix product, reset on zero) | O(1) | O(1) | The expected answer, both operations O(1). |

---

## 11. Key Takeaways

Product of the Last K Numbers is prefix sums adapted to products: division replaces subtraction for range queries, with the one added wrinkle that a zero anywhere breaks the technique and requires an explicit reset.

### Common Mistakes

- Forgetting to reset the prefix product list on a zero, which would otherwise attempt to divide by zero or produce an incorrect result.
- Not returning 0 immediately when k reaches past the last reset point, instead of trying (and failing) to compute a division-based answer.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| getProduct(k) where k spans a zero | Returns 0 directly, via the reset-detection check. |
| No zero ever added | The prefix product list simply keeps growing, and every getProduct is a direct division. |

### Interview Tips

Explicitly calling out the "prefix sum, but with products and a zero-triggered reset" framing shows the connection to a well-known technique clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what breaks a running prefix product"**, think: a zero, since it can never be divided back out; reset the tracking there instead.

### Interview Follow-up Questions

- How would you support negative numbers in the stream as well?
- How would you adapt this same idea to answer range MIN or MAX queries instead of products?

### Pattern Connections

- Prefix sums, the direct parent pattern, adapted here from addition/subtraction to multiplication/division.

> **Complexity Summary**
> 
> The brute force runs add in O(1) and getProduct in O(k). The optimized prefix-product approach runs both in O(1). Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** a running prefix product, the multiplicative analog of prefix sums, with a reset on zero.
- **Core Idea:** maintain a prefix product list, resetting to [1] on any zero; getProduct(k) is the last prefix divided by the prefix k steps back, or 0 if that reaches past the last reset.
- **Time:** O(k) per getProduct for the brute force, O(1) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** a zero breaks the division-based prefix-product technique, requiring an explicit reset rather than special-case division logic.
- **Interview Difficulty:** a clean extension of prefix sums, with the zero-handling being the one real subtlety.
- **One line memory trick:** prefix products, division for queries, reset on zero.

---

# Practice in the code editor

## Problem

Design an algorithm that accepts a stream of integers and retrieves the product of the last k integers of the stream.

Implement the ProductOfNumbers class:
- ProductOfNumbers() Initializes the object with an empty stream.
- void add(int num) Appends the integer num to the stream.
- int getProduct(int k) Returns the product of the last k numbers in the current list. You can assume that the current list always has at least k numbers.

The test cases are generated so that, at any time, the product of any contiguous sequence of numbers will fit into a single 32-bit integer without overflowing.

num can be 0. Any window of the last k numbers that includes a 0 has product 0, so a prefix product approach must handle zeros, for example by clearing the stored prefix products whenever a 0 is added and answering 0 when k reaches back past that 0.

Follow up: Can you implement both getProduct and add to work in O(1) time complexity instead of O(k) time complexity?

Input format: the first line contains q, the number of operations. Each of the next q lines is either "add num" or "getProduct k". The stream starts empty.

Output format: for each getProduct operation, in the given order, print the returned product on its own line. add operations print nothing.

## Examples

**Example 1**

```
Input:  operations = ["add","add","add","add","add","getProduct","getProduct"], values = [3,0,2,5,4,2,3]
Output: [20,40]
```

After the five add calls the stream is [3,0,2,5,4]. getProduct(2) multiplies the last 2 numbers: 5 * 4 = 20. getProduct(3) multiplies the last 3 numbers: 2 * 5 * 4 = 40.
**Example 2**

```
Input:  operations = ["add","add","add","add","add","getProduct"], values = [3,0,2,5,4,4]
Output: [0]
```

The stream is [3,0,2,5,4]. The last 4 numbers are 0, 2, 5 and 4, and because the window includes the 0 the product is 0.

## Constraints

- `0 <= num <= 100`
- `1 <= k <= 4 * 10^4`
- `At most 4 * 10^4 calls will be made to add and getProduct`
- `The product of the stream at any point in time will fit in a 32-bit integer`

## Hints

<details><summary>Hint 1</summary>

Maintain a running prefix product, like a prefix sum but with multiplication.

</details>

<details><summary>Hint 2</summary>

Reset the prefix product list to [1] whenever a 0 is added, since division cannot handle a zero.

</details>

<details><summary>Hint 3</summary>

getProduct(k) is the last prefix divided by the prefix k steps back, or 0 if k reaches past the last reset.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;

    // Write your solution here.
    // For q operations, each "add num" (no output) or "getProduct k" (print the
    // product), implement the running product tracker.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = sc.nextInt();

        // Write your solution here.
        // For q operations, each "add num" (no output) or "getProduct k" (print the
        // product), implement the running product tracker.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # For q operations, each "add num" (no output) or "getProduct k" (print the
    # product), implement the running product tracker.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// For q operations, each "add num" (no output) or "getProduct k" (print the
// product), implement the running product tracker.

```

## Sample test cases

**Test 1**

Input:

```
7
add 3
add 0
add 2
add 5
add 4
getProduct 2
getProduct 3
```

Expected output:

```
20
40
```

