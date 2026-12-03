# K-th Beautiful String

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: sorting, combinatorics, construction · Category: Sorting And Searching

> Find the k-th string, in alphabetical order, among every length n string with exactly 2 letters b and the rest letter a, using a direct block walking construction.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1328b-kth-beautiful-string  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1328b-kth-beautiful-string

## Problem Statement

Given n and k, consider every string of length n that contains exactly 2 letters b and every other letter a, listed in alphabetical order. Find the k-th string in that list.

![Every string of length n with exactly 2 b letters, listed in alphabetical order, and the goal is to find the k-th one directly.](../images/cf-1328b-kth-beautiful-string/1786388530133-269149561.png)

*Every string of length n with exactly 2 b letters, listed in alphabetical order, and the goal is to find the k-th one directly.*

| Field | Detail |
|---|---|
| Problem Summary | Find the k-th string, in alphabetical order, among every length n string containing exactly 2 letters b and the rest letter a. |
| Input | The length n and the target position k. |
| Output | The k-th such string in alphabetical order. |
| Constraints | n can be large enough that generating and sorting every possible string directly is far too slow. |
| Requirements | k is always guaranteed to be within the total number of such strings, so an answer always exists. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Combinatorial digit construction, recognizing that the position of the first b letter divides all valid strings into ordered blocks, and the position within a block is determined directly by the position of the second b letter. |
| Difficulty | Beginner |
| Tags | Sorting, Combinatorics, Construction |
| Interview Focus | Recognizing that alphabetical order here is entirely controlled by how far right the b letters can be pushed, and translating that directly into a block by block construction instead of generating and sorting every string. |

---

## Understand the Problem

Since letter a comes before letter b alphabetically, a string with its first b pushed as far right as possible is always smaller than a string with its first b appearing earlier, because more leading a letters always beats a b letter appearing sooner. This means every string with the same first b position forms 1 block, and within that block, pushing the second b as far right as possible again gives the smallest string in that block. Counting how many strings belong to each possible first b position, and walking through those blocks in order, directly locates the k-th string.

> **A Simple Way to Picture This**
> 
> Picture the 2 b letters starting pushed all the way to the right, giving the very smallest string, and then imagine slowly walking 1 of them leftward, generating the next several strings in order before the other one also has to move.

---

## Understand with Examples

### Example: n equals 5, k equals 4

The first 3 strings in order are aaabb, aabab, and aabba, all sharing a first b at the 4th position, counted from 1. The 4th string moves the first b 1 position to the left, to the 2nd position, and pushes the second b as far right as possible, giving abaab.

![Once the block for a given first b position runs out, the first b shifts 1 step to the left, starting a new block of strings.](../images/cf-1328b-kth-beautiful-string/1786388532331-858033300.png)

*Once the block for a given first b position runs out, the first b shifts 1 step to the left, starting a new block of strings.*

### Example: n equals 5, k equals 10

With only 10 total valid strings for n equal to 5, the 10th and last string in order has both b letters pushed as far left as possible, giving bbaaa, the largest string in the entire list.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a b letter positioned further to the right always makes a string alphabetically smaller than the same string with that b positioned further left.  
>   
> Observation 2: every string sharing the same first b position forms 1 contiguous block within the overall sorted order.  
>   
> Observation 3: the number of strings in a block equals the number of valid positions remaining to the right of the first b for the second b.  
>   
> Observation 4: walking through candidate first b positions from right to left, subtracting each block's size from k, locates exactly which block the k-th string falls into.  
>   
> Observation 5: once the correct block is found, what remains of k directly determines the second b's position within that block.

![Each possible first b position defines its own block of strings, and walking through these blocks in order locates the k-th string directly.](../images/cf-1328b-kth-beautiful-string/1786388534199-136671809.png)

*Each possible first b position defines its own block of strings, and walking through these blocks in order locates the k-th string directly.*

This turns the problem into walking through a small number of candidate first b positions, rather than generating and sorting every possible string.

---

## Brute Force Solution

A brute force approach might generate every possible string directly by trying every pair of positions for the 2 b letters, sort all of them alphabetically, and pick out the k-th one from that sorted list.

### Step by step algorithm

- Try every possible pair of positions for the 2 b letters within the string.
- For each pair, construct the resulting string, placing a everywhere else.
- Collect every such string into a list.
- Sort the entire list alphabetically.
- Report the k-th string from the sorted list.

![Generating and sorting every possible string directly repeats far more work than counting block sizes and walking through them.](../images/cf-1328b-kth-beautiful-string/1786388536057-280340711.png)

*Generating and sorting every possible string directly repeats far more work than counting block sizes and walking through them.*

**python**

```python
def brute_force(n, k):
    from itertools import combinations
    strings = []

    for i, j in combinations(range(n), 2):
        s = ["a"] * n
        s[i] = "b"
        s[j] = "b"
        strings.append("".join(s))

    strings.sort()
    return strings[k - 1]
```

**java**

```java
static String bruteForce(int n, long k) {
    // Generate every possible string directly, sort them all
    // alphabetically, and pick out the k-th one.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

**cpp**

```cpp
string bruteForce(int n, long long k) {
    // Generate every possible string directly, sort them all
    // alphabetically, and pick out the k-th one.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

### Why the code is written this way

- Every possible pair of b positions is generated directly, guaranteeing correctness by exhaustive construction.
- Sorting the full list matches the problem's own alphabetical ordering requirement exactly.
- This approach works correctly on small values of n, but the number of possible strings grows with the square of n, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Generating every possible pair of b positions, and then sorting the entire resulting list, means both the memory used and the time spent grow with the square of n, which becomes completely impractical once n approaches the actual problem's guaranteed scale of up to 100000.

> **Time and Space Complexity**
> 
> Time: O(n squared log of n squared), from generating and sorting every possible string.  
> Space: O(n squared), for storing every possible string.

This motivates counting how many strings belong to each possible first b position directly, avoiding ever generating or sorting the full list.

---

## Optimize the Solution

Walk through candidate positions for the first b, starting from as far right as possible, subtracting each position's block size from k until the correct block is found, then use what remains of k to directly place the second b within that block.

![Subtracting block sizes while walking through candidate first b positions locates the correct block directly, without ever generating a single string early.](../images/cf-1328b-kth-beautiful-string/1786388537948-892307771.png)

*Subtracting block sizes while walking through candidate first b positions locates the correct block directly, without ever generating a single string early.*

- Start considering the first b at the rightmost possible position that still leaves room for a second b after it.
- Compute how many strings share this first b position, equal to the number of valid positions remaining for the second b.
- If k is larger than this count, subtract the count from k and move the first b 1 position to the left, repeating.
- Once k fits within the current block, use its remaining value to directly determine the second b's position within that block.
- Construct the final string by placing b at both determined positions and a everywhere else.

---

## Optimized Solution

### Dry run for n equals 5, k equals 4

The first b starts at position 4, counted from 1, with a block size of 1, covering just k equal to 1. Since k equal to 4 exceeds this, 1 is subtracted, leaving 3, and the first b moves to position 3, with a block size of 2, covering k equal to 2 and 3 after subtraction. Since 3 still exceeds 2, 2 more is subtracted, leaving 1, and the first b moves to position 2, with a block size of 3. Now 1 fits within this block directly, placing the second b at the rightmost available position, position 5, giving the string abaab, matching the earlier worked example.

### Why This Works

Since a first b positioned further right always produces smaller strings than any first b positioned further left, walking through candidate first b positions from right to left, in the exact order strings actually appear alphabetically, correctly locates which block the k-th string falls into by simply subtracting block sizes along the way. Once inside the correct block, the second b follows the identical reasoning, positioned to directly match whatever remains of k, since within a fixed first b position, moving the second b further right also always produces the smaller strings first.

![Once the first b's position is fixed, the same right-to-left reasoning places the second b using whatever remains of k.](../images/cf-1328b-kth-beautiful-string/1786388539633-275598447.png)

*Once the first b's position is fixed, the same right-to-left reasoning places the second b using whatever remains of k.*

### Code walkthrough

**python**

```python
def solve(n, k):
    first_b = n - 2
    while k > (n - 1 - first_b):
        k -= (n - 1 - first_b)
        first_b -= 1

    second_b = n - k

    s = ["a"] * n
    s[first_b] = "b"
    s[second_b] = "b"
    return "".join(s)
```

**java**

```java
static String solve(int n, long k) {
    int firstB = n - 2;
    while (k > (n - 1 - firstB)) {
        k -= (n - 1 - firstB);
        firstB--;
    }
    int secondB = (int) (n - k);

    char[] s = new char[n];
    Arrays.fill(s, 'a');
    s[firstB] = 'b';
    s[secondB] = 'b';
    return new String(s);
}
```

**cpp**

```cpp
string solve(int n, long long k) {
    int firstB = n - 2;
    while (k > (n - 1 - firstB)) {
        k -= (n - 1 - firstB);
        firstB--;
    }
    int secondB = n - (int)k;

    string s(n, 'a');
    s[firstB] = 'b';
    s[secondB] = 'b';
    return s;
}
```

---

## Further Optimization (If Possible)

Since the block walking loop advances at least 1 position each time, it runs at most n times, and combined with building the final string in 1 pass, this approach is already linear in n, which is optimal, since every position of the output string must be written at least once.

> **Why There Is Only One Real Rule Here**
> 
> The final string has n characters, every one of which must be written at least once, which is already achieved directly, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (generate and sort every string) | O(n squared log of n squared) | O(n squared) | Correct on tiny values only, completely impractical at the actual problem's guaranteed scale. |
| Block walking construction | O(n) | O(n) for the output string | The expected and correct approach, directly locating the answer without generating or sorting anything else. |

---

## Key Takeaways

The core idea is that the first b letter's position divides every valid string into ordered blocks, and walking through those blocks from right to left, subtracting their sizes from k, directly constructs the k-th string without ever generating or sorting the full list.

### Common Mistakes

- Forgetting that a b letter positioned further right makes a string smaller, and reasoning about the order backward.
- Miscounting the block size for a given first b position, forgetting it equals the number of valid remaining positions for the second b.
- Using a signed integer type too small to hold k at the actual problem's largest scale.
- Forgetting to convert the final remaining value of k into the correct second b position correctly.

### Edge Cases

| Case | Detail |
|---|---|
| k equal to 1 | Correctly results in both b letters pushed as far right as possible, the smallest valid string. |
| k equal to the total number of valid strings | Correctly results in both b letters pushed as far left as possible, the largest valid string. |
| The smallest allowed value of n | Correctly handled by the same block walking construction. |
| k landing exactly at a block boundary | Correctly handled, since the comparison correctly decides whether to move to the next block. |

### Interview Tips

This problem rewards recognizing that alphabetical ordering among strings built from a small, fixed set of special characters can often be translated directly into a digit by digit, or block by block, construction, similar to converting a rank into a combinatorial sequence. Clearly explaining why pushing distinguishing characters rightward produces smaller strings demonstrates solid ordering intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were 3 b letters instead of 2, think about how the block walking idea would need to nest 1 more level deep, choosing each b position in turn.  
>   
> If they say what if you needed the rank of a given string instead of the string at a given rank, think about how the same block size counting would run in reverse.  
>   
> If they say can you avoid the while loop and find the first b position directly, think about searching for it using a closed form or binary search over block size sums.

### Interview Follow up Questions

- How would this approach generalize to strings containing 3 or more special characters instead of exactly 2?
- How would you compute the alphabetical rank of a given string, the reverse of this problem?
- Can you find the first b position directly using a formula or binary search instead of a step by step walk?
- What would change if the alphabet order between a and b were reversed?

### Pattern Connections

- Combinatorial digit construction, a technique that recurs whenever a specific ranked item needs to be built directly from a counted structure.
- Block size counting, a widely useful technique for translating an ordering rule into a direct positional construction.
- Recognizing character position as the sole driver of alphabetical order in a repetitive alphabet, a useful observation for many string ranking problems.

> **Complexity Summary**
> 
> The block walking construction approach runs in O(n) time, from walking through candidate first b positions and building the output string, using O(n) space for the output string itself.

---

## Final Summary

- Pattern: combinatorial digit construction using block size counting.
- Core Idea: the first b letter's position divides all valid strings into ordered blocks, and walking through them from right to left directly locates the k-th string.
- Time: O(n), from the block walking loop and constructing the final string.
- Space: O(n), for the output string.
- Most Important Observation: a b letter positioned further right always makes a string alphabetically smaller.
- Interview Difficulty: beginner, once the block structure of the ordering is recognized.
- One line memory trick: push both b letters right for the smallest strings, and walk blocks leftward to find the k-th one directly.

---

# Practice in the code editor

## Problem

For a given integer n (n > 2), write down all the strings of length n which contain n - 2 letters 'a' and two letters 'b', in lexicographical (alphabetical) order.

Recall that a string s of length n is lexicographically less than a string t of length n if there exists an index i (1 <= i <= n) such that s_i < t_i and s_j = t_j for every j < i.

For example, for n = 5 the strings are, in order:
- aaabb
- aabab
- aabba
- abaab
- ababa
- abbaa
- baaab
- baaba
- babaa
- bbaaa

Such a list always contains exactly n(n - 1)/2 strings. You are given n and k (1 <= k <= n(n - 1)/2). Print the k-th string of the list.

The original Codeforces problem has several test cases per input; this version reads a single pair n, k.

Input format: a single line with two integers n and k.

Output format: print the k-th string of the list, a string of length n made of the letters a and b.

## Examples

**Example 1**

```
Input:  n = 5, k = 4
Output: abaab
```

The list for n = 5 is aaabb, aabab, aabba, abaab, ...; the 4th string is abaab.
**Example 2**

```
Input:  n = 5, k = 10
Output: bbaaa
```

bbaaa is the last of the 10 strings, because both b letters are as far left as possible.
**Example 3**

```
Input:  n = 3, k = 1
Output: abb
```

For n = 3 the list is abb, bab, bba, so the 1st string is abb.

## Constraints

- `3 <= n <= 10^5`
- `1 <= k <= min(2 * 10^9, n(n - 1)/2)`

## Hints

<details><summary>Hint 1</summary>

A b letter positioned further right always makes the string smaller.

</details>

<details><summary>Hint 2</summary>

Every string sharing the same first b position forms 1 block, with size equal to how many positions remain for the second b.

</details>

<details><summary>Hint 3</summary>

Walk through candidate first b positions from right to left, subtracting block sizes from k, then place the second b using what remains.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long k;
    cin >> n >> k;

    // Write your solution here.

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
        long k = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, k] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 4
```

Expected output:

```
abaab
```

