# Petya and Strings

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: strings, implementation · Category: CF implementation And Simulation

> Comparing two equal length strings in dictionary order while ignoring letter case.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-112a-petya-and-strings  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-112a-petya-and-strings

## 1. Problem Statement

Petya got two strings of the same length as a present. The strings only contain uppercase and lowercase Latin letters, and letter case does not matter for comparing them, an uppercase letter is treated exactly the same as its lowercase version. We need to compare the two strings in dictionary order and report the result.

![Two equal length strings are compared in dictionary order, treating upper and lower case letters as identical.](../images/cf-112a-petya-and-strings/1786229314247-943444742.png)

*Two equal length strings are compared in dictionary order, treating upper and lower case letters as identical.*

| Field | Detail |
|---|---|
| Problem Summary | Given two strings of equal length, compare them in dictionary order while ignoring letter case, and report which one is smaller. |
| Input | Two lines, each containing one string, both of the same length. |
| Output | Print -1 if the first string is smaller, 1 if the second string is smaller, or 0 if they are equal once case is ignored. |
| Constraints | Each string has length between 1 and 100. Both strings consist only of uppercase and lowercase Latin letters, and are guaranteed to be the same length. |
| Requirements | Comparison must be case insensitive, meaning A and a are treated as the same letter. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Case insensitive string comparison. |
| Difficulty | Beginner |
| Tags | Strings, Implementation |
| Interview Focus | Normalizing text before comparing it, and knowing how a language's built in string comparison actually works under the hood. |

---

## 3. Understand the Problem

Dictionary order compares two strings letter by letter, from the very first position. As soon as one letter differs, the string with the smaller letter at that position is considered smaller overall. If every letter matches all the way through, the two strings are equal. The only twist here is that letter case must be ignored while comparing, so A and a are treated as identical, and only the underlying letter matters.

> **A Simple Way to Picture This**
> 
> Picture reading both words out loud in a lowercase voice, ignoring which letters happen to be capitalized. Whichever word would come first in a normal dictionary, using that lowercase reading, is the smaller string.

---

## 4. Understand with Examples

### Example: abs vs Abz

Reading both strings in lowercase gives abs and abz. The first two letters, a and b, match exactly. At the third position, s comes before z in the alphabet, so abs is smaller. The answer is -1.

![Lowercasing both strings first makes the comparison a simple letter by letter check.](../images/cf-112a-petya-and-strings/1786229316533-940108759.png)

*Lowercasing both strings first makes the comparison a simple letter by letter check.*

### Example: aaaa vs aaaA

Reading both strings in lowercase gives aaaa and aaaa. Every letter matches, so the strings are equal once case is ignored. The answer is 0, even though the original strings were not written with identical capitalization.

![Once both strings are read in lowercase, they turn out to be identical, so the answer is 0.](../images/cf-112a-petya-and-strings/1786229318535-769656228.png)

*Once both strings are read in lowercase, they turn out to be identical, so the answer is 0.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Case does not matter for the comparison, only the underlying letter identity does, so A and a must be treated as equal.  
>   
> Observation 2: Dictionary order comparison happens position by position, and the very first differing position decides the outcome.  
>   
> Observation 3: If no position ever differs, the strings are equal, and the answer is 0.  
>   
> Observation 4: Since both strings are guaranteed to be the same length, there is no need to handle strings of different lengths as a special case here.

![Normalize the letters, then compare using ordinary dictionary order rules.](../images/cf-112a-petya-and-strings/1786229320201-631025681.png)

*Normalize the letters, then compare using ordinary dictionary order rules.*

This means the whole task reduces to comparing two strings position by position, after making sure letter case is no longer a factor.

---

## 6. Brute Force Solution

A straightforward way to handle the case insensitive part is to first build a brand new lowercase copy of each entire string, and only then compare those two new copies from start to finish.

### Step by step algorithm

- Create a new string that holds the lowercase version of the first string, one character at a time.
- Create a new string that holds the lowercase version of the second string, one character at a time.
- Compare the two brand new lowercase strings using ordinary string comparison.
- Print -1, 1, or 0 depending on the comparison result.

![Two full lowercase copies of the strings are built first, and only then compared.](../images/cf-112a-petya-and-strings/1786229322084-196315353.png)

*Two full lowercase copies of the strings are built first, and only then compared.*

**python**

```python
def main():
    a = input()
    b = input()

    # build brand new lowercase copies of both strings first
    lower_a = ""
    for ch in a:
        lower_a += ch.lower()

    lower_b = ""
    for ch in b:
        lower_b += ch.lower()

    if lower_a < lower_b:
        print(-1)
    elif lower_a > lower_b:
        print(1)
    else:
        print(0)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String a = sc.nextLine();
        String b = sc.nextLine();

        StringBuilder lowerA = new StringBuilder();
        for (char ch : a.toCharArray()) {
            lowerA.append(Character.toLowerCase(ch));
        }

        StringBuilder lowerB = new StringBuilder();
        for (char ch : b.toCharArray()) {
            lowerB.append(Character.toLowerCase(ch));
        }

        int cmp = lowerA.toString().compareTo(lowerB.toString());
        if (cmp < 0) System.out.println(-1);
        else if (cmp > 0) System.out.println(1);
        else System.out.println(0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string a, b;
    getline(cin, a);
    getline(cin, b);

    string lowerA, lowerB;
    for (char ch : a) lowerA += tolower(ch);
    for (char ch : b) lowerB += tolower(ch);

    if (lowerA < lowerB) cout << -1 << "\n";
    else if (lowerA > lowerB) cout << 1 << "\n";
    else cout << 0 << "\n";
    return 0;
}
```

### Why the code is written this way

- Building full lowercase copies first makes the final comparison step simple, but it requires extra memory to hold both new strings.
- Both copies are always built completely, even if the two strings actually differ at the very first letter.
- The comparison itself is correct, since comparing two fully lowercased strings gives the same order as a case insensitive comparison.

---

## 7. Analyze the Brute Force

This method is correct, since building full lowercase copies and comparing them produces exactly the same dictionary order as a proper case insensitive comparison.

> **Time and Space Complexity**
> 
> Time: O(n), where n is the length of the strings, since every character is visited once while building the lowercase copies.  
> Space: O(n) extra, for the two new lowercase strings that get created.

This works fine for the given limits, but it always pays for two full new strings in memory, even in cases where the very first letter already decides the answer.

---

## 8. Optimize the Solution

Instead of building two entirely new strings first, we can walk through both strings together, one position at a time, lowercasing only the two letters being compared right now. As soon as a difference is found, we can stop immediately and report the result, without looking at any of the remaining letters.

- Walk through both strings together, one index at a time.
- At each index, lowercase just the two letters at that position, nothing else.
- If the letters differ, immediately report which string is smaller and stop.
- If every position matches, the strings are equal, so print 0.

---

## 9. Optimized Solution

### Dry run for abs vs Abz

At position 0, a and A both lowercase to a, so we move on. At position 1, b and b already match. At position 2, s lowercases to s and z lowercases to z, and s comes before z, so we immediately print -1 without needing to build any new strings.

### Why This Works

Comparing letters one position at a time, using dictionary order rules, gives exactly the same result as comparing two fully lowercased strings, since dictionary order is decided entirely by the first position where two strings differ. Lowercasing letters on the fly avoids creating any new full length string.

![Letters are compared one position at a time, lowercased only as needed, stopping at the first difference.](../images/cf-112a-petya-and-strings/1786229323816-606927823.png)

*Letters are compared one position at a time, lowercased only as needed, stopping at the first difference.*

### Code walkthrough

**python**

```python
def main():
    a = input()
    b = input()

    for i in range(len(a)):
        ca = a[i].lower()
        cb = b[i].lower()
        if ca < cb:
            print(-1)
            return
        if ca > cb:
            print(1)
            return

    print(0)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String a = sc.nextLine();
        String b = sc.nextLine();

        for (int i = 0; i < a.length(); i++) {
            char ca = Character.toLowerCase(a.charAt(i));
            char cb = Character.toLowerCase(b.charAt(i));
            if (ca < cb) {
                System.out.println(-1);
                return;
            }
            if (ca > cb) {
                System.out.println(1);
                return;
            }
        }
        System.out.println(0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string a, b;
    getline(cin, a);
    getline(cin, b);

    for (size_t i = 0; i < a.size(); i++) {
        char ca = tolower(a[i]);
        char cb = tolower(b[i]);
        if (ca < cb) {
            cout << -1 << "\n";
            return 0;
        }
        if (ca > cb) {
            cout << 1 << "\n";
            return 0;
        }
    }
    cout << 0 << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already avoids building any extra strings and can stop as soon as the first difference is found, so there is no meaningful algorithmic work left to remove. Since the strings are at most 100 characters long, both methods run essentially instantly, but only the optimized version avoids allocating extra memory and can exit early on strings that differ near the start.

> **Why There Is Only One Real Comparison Here**
> 
> Once letter case is handled correctly, dictionary order comparison has nothing left to simplify, it is already the most direct way to compare two strings.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build lowercase copies first) | O(n) | O(n) | Correct, but always spends memory on two new strings, even when they differ at the first letter. |
| Optimized (compare on the fly, exit early) | O(n) worst case | O(1) extra | The expected answer, avoiding extra memory and exiting as soon as a difference is found. |

---

## 12. Key Takeaways

The core idea is normalizing letter case before comparing, and understanding that dictionary order comparison only needs to look as far as the first differing position.

### Common Mistakes

- Comparing the original strings directly without lowercasing them, which would treat uppercase and lowercase letters as different, giving a wrong ordering.
- Printing true or false instead of the specific -1, 0, or 1 values the problem expects.
- Assuming the two strings could have different lengths, when the problem guarantees they are always the same length.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Strings identical except for letter case | Treated as equal, answer is 0. |
| Strings differ only at the very last letter | Every earlier letter matches, and the last letter decides the answer. |
| Strings differ at the very first letter | The comparison can stop immediately, without checking the rest. |
| Strings of length 1 | Works the same way, a single letter comparison after lowercasing. |

### Interview Tips

This problem is really about knowing that case insensitive comparison means normalizing case first, not writing a special comparison function. Mentioning that dictionary order only needs the first differing position, not the entire string, shows a clear understanding of how string comparison actually works.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid extra memory, think about comparing letters one position at a time instead of building new lowercase strings.  
> If they say what if the strings could be different lengths, think about comparing up to the shorter length first, then treating the longer string as bigger if all shared letters matched.  
> If they say what if we needed to sort many such strings, think about using a case insensitive key function so any standard sort can use it directly.

### Interview Follow up Questions

- How would you compare the strings if they could have different lengths?
- How would you sort a whole list of strings using this same case insensitive rule?
- What changes if the comparison needs to support Unicode letters, not just Latin letters?

### Pattern Connections

- Any comparison problem where a normalization step, like lowercasing, must happen before the actual comparison logic runs.
- Dictionary order comparison problems in general, where the first differing position always decides the result.
- Case insensitive matching problems, such as checking whether two words are anagrams or duplicates regardless of capitalization.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time in the worst case and O(1) extra space, comparing letters one at a time and stopping as soon as a difference appears.

---

## 13. Final Summary

- Pattern: case insensitive string comparison using dictionary order.
- Core Idea: normalize letter case while comparing, and stop as soon as the first differing position is found.
- Time: O(n) for both methods in the worst case, where n is the string length.
- Space: O(n) extra for the brute force method, O(1) extra for the optimized method.
- Most Important Observation: dictionary order only needs the first differing position, the rest of the string does not matter once that is found.
- Interview Difficulty: easy, a clean example of normalizing input before comparing it.
- One line memory trick: lowercase as you compare, and stop the moment two letters disagree.

---

# Practice in the code editor

## Problem

Little Petya loves presents. His mum bought him two strings of the same size for his birthday. The strings consist of uppercase and lowercase Latin letters.

Now Petya wants to compare those two strings lexicographically. The case of the letters does not matter: an uppercase letter is considered equal to the corresponding lowercase letter. Help Petya perform the comparison.

Lexicographic comparison works as follows: find the first position where the two strings differ (ignoring case). The string with the letter that comes earlier in the alphabet at that position is the smaller one. If there is no such position, the strings are equal.

Input format: Each of the first two lines contains one of the purchased strings. The strings have the same length and consist only of uppercase and lowercase Latin letters.

Output format: Print -1 if the first string is less than the second one, 1 if the second string is less than the first one, and 0 if the strings are equal.

## Examples

**Example 1**

```
Input:  s1 = "aaaa", s2 = "aaaA"
Output: 0
```

Ignoring case both strings are aaaa, so they are equal.
**Example 2**

```
Input:  s1 = "abs", s2 = "Abz"
Output: -1
```

The first difference is at position 3: s comes before z, so the first string is smaller and the answer is -1.
**Example 3**

```
Input:  s1 = "abcdefg", s2 = "AbCdEfF"
Output: 1
```

The first difference is at the last position: g comes after f, so the second string is smaller and the answer is 1.

## Constraints

- `1 <= length of each string <= 100`
- `Both strings have the same length`
- `The strings consist only of uppercase and lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

Letter case should not affect the comparison, treat A and a as the same letter.

</details>

<details><summary>Hint 2</summary>

Compare the strings position by position, and stop at the first position where they differ.

</details>

<details><summary>Hint 3</summary>

If no position ever differs, the strings are equal.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string a, b;
    getline(cin, a);
    getline(cin, b);

    // Write your solution here.
    // Compare a and b case insensitively, print -1, 0, or 1.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String a = sc.nextLine();
        String b = sc.nextLine();

        // Write your solution here.
        // Compare a and b case insensitively, print -1, 0, or 1.
    }
}

```

**python**

```python
def main():
    a = input()
    b = input()

    # Write your solution here.
    # Compare a and b case insensitively, print -1, 0, or 1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const a = lines[0].trim();
const b = lines[1].trim();

// Write your solution here.
// Compare a and b case insensitively, print -1, 0, or 1.

```

## Sample test cases

**Test 1**

Input:

```
aaaa
aaaA
```

Expected output:

```
0
```
**Test 2**

Input:

```
abs
Abz
```

Expected output:

```
-1
```

