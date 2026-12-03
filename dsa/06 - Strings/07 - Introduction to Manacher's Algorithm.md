# Introduction to Manacher's Algorithm

*Strings › Manacher's Algorithm*

> Learn how Manachers Algorithm finds the longest palindromic substring in linear time by reusing information from previously found palindromes

Source: https://algorithmxlr8.io/dsa-topic/strings-manacher-s-algorithm

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/strings-manacher-s-algorithm-402b95034bdcfd0f9610.mp4)

[![Video lesson](images/strings-manacher-s-algorithm/video-poster.webp)](https://media.algorithmxlr8.io/dsa/strings-manacher-s-algorithm-402b95034bdcfd0f9610.mp4)

## Introduction

**Manacher's algorithm** finds the longest palindromic substring of a string in **O(n)** time. A **palindrome** is a string that reads the same forwards and backwards, like `"level"` or `"abba"`.

Think of a mirror placed in the middle of a long word. If you know what stands on the left of the mirror, you already know what the right side shows. Manacher's algorithm uses such mirrors again and again, so it never checks the same letters twice.

Palindrome questions come up often in interviews. The usual answer takes O(n²) time. Manacher's algorithm brings it down to O(n) by reusing work it has already done.

By the end you will be able to run it by hand on a small string and write it from memory.

![s = abaaba becomes t = #a#b#a#a#b#a#. One pass over t finds the largest radius and gives the answer abaaba](images/strings-manacher-s-algorithm/01-overview-8629dac3.png)

*Add # marks, make one pass and read the answer from the largest radius.*

## 1. The Problem It Solves

Given a string `s`, find its **longest palindromic substring**. A **substring** is a block of characters that sit next to each other with no gaps.

For `s = "babad"` the answer is `"bab"`. The substring `"aba"` is also correct because it has the same length 3. Either one may be returned.

### The Brute Force Way

Check every substring and test whether it is a palindrome. There are about n² / 2 substrings and each test takes up to n steps. That is **O(n³)** time.

A dynamic programming table can remember which inner substrings are palindromes. That brings the time down to O(n²), but the table itself needs O(n²) memory.

### Expand Around Centre

A better idea is to pick a **centre** and grow outwards. While the character on the left equals the character on the right, the palindrome gets one bigger on each side.

![In babad the centre i = 1 holds a. s0 and s2 are both b so the palindrome grows to bab, then index −1 is outside and it stops](images/strings-manacher-s-algorithm/02-expand-center-c5237e3b.png)

*Expanding from centre i = 1 finds bab with length 3.*

A palindrome of odd length has one middle letter, like `"bab"`. A palindrome of even length has its middle in the gap between two letters, like `"bb"` in `"cbbd"`. So this method tries both kinds of centre at every index.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

int expand(const string& s, int l, int r) {
    while (l >= 0 && r < (int)s.size() && s[l] == s[r]) {
        l--;
        r++;
    }
    return r - l - 1;
}

string longestPalindromeExpand(const string& s) {
    int start = 0, maxLen = 0;
    for (int i = 0; i < (int)s.size(); i++) {
        int len1 = expand(s, i, i);
        int len2 = expand(s, i, i + 1);
        int len = max(len1, len2);
        if (len > maxLen) {
            maxLen = len;
            start = i - (len - 1) / 2;
        }
    }
    return s.substr(start, maxLen);
}

int main() {
    cout << "longestPalindromeExpand(\"babad\") = " << longestPalindromeExpand("babad") << "\n";
    cout << "longestPalindromeExpand(\"cbbd\") = " << longestPalindromeExpand("cbbd") << "\n";
    cout << "longestPalindromeExpand(\"abaaba\") = " << longestPalindromeExpand("abaaba") << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int expand(String s, int l, int r) {
        while (l >= 0 && r < s.length() && s.charAt(l) == s.charAt(r)) {
            l--;
            r++;
        }
        return r - l - 1;
    }

    static String longestPalindromeExpand(String s) {
        int start = 0, maxLen = 0;
        for (int i = 0; i < s.length(); i++) {
            int len1 = expand(s, i, i);
            int len2 = expand(s, i, i + 1);
            int len = Math.max(len1, len2);
            if (len > maxLen) {
                maxLen = len;
                start = i - (len - 1) / 2;
            }
        }
        return s.substring(start, start + maxLen);
    }

    public static void main(String[] args) {
        System.out.println("longestPalindromeExpand(\"babad\") = " + longestPalindromeExpand("babad"));
        System.out.println("longestPalindromeExpand(\"cbbd\") = " + longestPalindromeExpand("cbbd"));
        System.out.println("longestPalindromeExpand(\"abaaba\") = " + longestPalindromeExpand("abaaba"));
    }
}
```

**python**

```python
def expand(s, l, r):
    while l >= 0 and r < len(s) and s[l] == s[r]:
        l -= 1
        r += 1
    return r - l - 1


def longest_palindrome_expand(s):
    start, max_len = 0, 0
    for i in range(len(s)):
        len1 = expand(s, i, i)
        len2 = expand(s, i, i + 1)
        length = max(len1, len2)
        if length > max_len:
            max_len = length
            start = i - (length - 1) // 2
    return s[start:start + max_len]


if __name__ == "__main__":
    print('longest_palindrome_expand("babad") =', longest_palindrome_expand("babad"))
    print('longest_palindrome_expand("cbbd") =', longest_palindrome_expand("cbbd"))
    print('longest_palindrome_expand("abaaba") =', longest_palindrome_expand("abaaba"))
```

**csharp**

```csharp
using System;

class Program
{
    static int Expand(string s, int l, int r)
    {
        while (l >= 0 && r < s.Length && s[l] == s[r])
        {
            l--;
            r++;
        }
        return r - l - 1;
    }

    static string LongestPalindromeExpand(string s)
    {
        int start = 0, maxLen = 0;
        for (int i = 0; i < s.Length; i++)
        {
            int len1 = Expand(s, i, i);
            int len2 = Expand(s, i, i + 1);
            int len = Math.Max(len1, len2);
            if (len > maxLen)
            {
                maxLen = len;
                start = i - (len - 1) / 2;
            }
        }
        return s.Substring(start, maxLen);
    }

    static void Main()
    {
        Console.WriteLine("LongestPalindromeExpand(\"babad\") = " + LongestPalindromeExpand("babad"));
        Console.WriteLine("LongestPalindromeExpand(\"cbbd\") = " + LongestPalindromeExpand("cbbd"));
        Console.WriteLine("LongestPalindromeExpand(\"abaaba\") = " + LongestPalindromeExpand("abaaba"));
    }
}
```

**go**

```go
package main

import "fmt"

func expand(s string, l, r int) int {
	for l >= 0 && r < len(s) && s[l] == s[r] {
		l--
		r++
	}
	return r - l - 1
}

func longestPalindromeExpand(s string) string {
	start, maxLen := 0, 0
	for i := 0; i < len(s); i++ {
		len1 := expand(s, i, i)
		len2 := expand(s, i, i+1)
		length := max(len1, len2)
		if length > maxLen {
			maxLen = length
			start = i - (length-1)/2
		}
	}
	return s[start : start+maxLen]
}

func main() {
	fmt.Println(`longestPalindromeExpand("babad") =`, longestPalindromeExpand("babad"))
	fmt.Println(`longestPalindromeExpand("cbbd") =`, longestPalindromeExpand("cbbd"))
	fmt.Println(`longestPalindromeExpand("abaaba") =`, longestPalindromeExpand("abaaba"))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

`expand` returns the length of the palindrome it found. The loop stops one step past each end, so that length is `r − l − 1`. Python and Go name the variable `length` because `len` is a built-in there.

### Why It Is Still Slow

There are 2n − 1 centres: n letters and n − 1 gaps. Each expansion can take up to n steps. For a string like `"aaaaaa"` almost every centre expands far, so the total is **O(n²)**.

The real waste is this. When two palindromes overlap, the second expansion compares letters that the first one already checked. Every centre starts again from zero and forgets what was learnt.

## 2. The Core Idea

Look at `s = "abaaba"`. The whole string is a palindrome. So its right half is the mirror image of its left half.

Say we already found the palindrome `"aba"` at indices 0 to 2. Its mirror image sits at indices 3 to 5. So `"aba"` must be there too, and we know it without comparing a single letter.

![abaaba with the known palindrome aba at indices 0 to 2 and its mirror copy aba at indices 3 to 5](images/strings-manacher-s-algorithm/03-core-idea-55d05feb.png)

*Inside a big palindrome the right side repeats the left side.*

> 💡 **Inside a known palindrome, the answer at a position equals the answer at its mirror position.** Only the part that reaches past the known palindrome must be checked letter by letter.

Why is this true? A palindrome reads the same from both ends. So every letter on the right has a twin at the same distance on the left. Whatever palindrome surrounds the twin is repeated around the letter on the right.

There is one limit. The copy is only promised while it stays inside the big palindrome. Past its edge we know nothing yet, so we compare letters there in the normal way.

## 3. The Separator Trick

Expand around centre had to try two kinds of centre: a letter and a gap. The mirror rule is much simpler with only one kind. Manacher's algorithm gets this by changing the string first.

Put a **separator**, usually `#`, between every two letters and at both ends. Call the new string `t`. For `s = "aba"` we get `t = "#a#b#a#"`, and `"abba"` becomes `"#a#b#b#a#"`.

![abba becomes #a#b#b#a# with its centre on the middle #, and aba becomes #a#b#a# with its centre on b](images/strings-manacher-s-algorithm/04-separator-5bfcd486.png)

*After adding # marks every palindrome has a single middle character.*

Now every palindrome in `t` has odd length. An odd palindrome of `s` keeps its middle letter as the centre. An even palindrome of `s` gets the `#` from its middle gap as the centre.

If `s` has n characters then `t` has **2n + 1** characters. Real letters sit at the odd indices of `t` and the marks sit at the even indices.

> **Note:** Positions i − k and i + k are always both even or both odd. So a `#` is only ever compared with another `#`, and the answer stays correct even if the input itself contains `#`.

## 4. The P Array

For every index i of `t`, `P[i]` is the **radius** of the longest palindrome centred at i. The radius is how many characters match on each side before a mismatch or the end of `t`.

In `t = "#a#b#a#"` the centre i = 3 holds `b`. Three characters match on each side, so `P[3] = 3`.

![t = #a#b#a# with centre i = 3 on b and three matching characters on each side, so P3 = 3, length 3 and start 0](images/strings-manacher-s-algorithm/05-p-array-15cd5983.png)

*P[3] = 3 because three characters match on each side of b.*

Two formulas turn a radius back into a substring of `s`.

- **Length** in s is `P[i]`.
- **Start** in s is `(i − P[i]) / 2`.

Why is the length exactly `P[i]`? The palindrome in `t` covers 2 × P[i] + 1 characters. Both of its ends are `#` marks, so it holds P[i] + 1 marks and P[i] real letters.

Why that start? The palindrome begins at index i − P[i] of `t`, which is a mark. The letter right after it is `s[(i − P[i]) / 2]`.

Check it on i = 3 with P[3] = 3. The length is 3 and the start is (3 − 3) / 2 = 0. That gives `s[0..2] = "aba"`, which is right.

So odd and even palindromes are read back the same way. The answer comes from the index with the largest P value. The only question left is how to fill P fast.

## 5. How It Works

We fill P from left to right. Two variables remember the palindrome that reaches furthest to the right so far.

- **`C`** is its centre.
- **`R`** is its right edge, so `R = C + P[C]`.

Say we reach index i and `i < R`. Then i sits inside that palindrome. Its **mirror** is the index at the same distance on the other side of C: `i' = 2 × C − i`. We have already computed `P[i']`.

The copy is only safe up to R, and the distance from i to R is `R − i`. So P[i] starts at `min(R − i, P[i'])` instead of 0.

![Decision chart: if i is not less than R start at radius 0 and expand. If Pi' is less than R − i then Pi equals Pi'. Otherwise start at R − i and expand past R](images/strings-manacher-s-algorithm/06-cases-5612a55a.png)

*Three cases decide where P[i] starts and whether it can grow.*

### The Three Cases

- **i is at R or past it.** No mirror is known. Start at radius 0 and expand like the slow method.
- **P[i'] is less than R − i.** The mirror palindrome fits fully inside the big one. Then P[i] = P[i'] exactly. The two letters that stopped the mirror are mirrored too, so they stop i as well.
- **P[i'] is R − i or more.** The mirror palindrome reaches the edge of the big one. We only know the letters up to R. So start at R − i and keep comparing letters past R.

One more detail about the last case. If P[i'] is strictly bigger than R − i, the first comparison past R always fails and P[i] = R − i. Real growth can happen only when P[i'] equals R − i.

### Move the Rightmost Palindrome

After P[i] is final, check whether `i + P[i] > R`. If it is, this palindrome reaches further right. Set `C = i` and `R = i + P[i]`.

> **Note:** The code does not branch on the three cases. It sets `P[i] = min(R − i, P[i'])` when i < R and then always runs the expand loop. In the second case that loop stops at once, so the result is the same.

## 6. Step by Step Example

Let us run it on `s = "abaaba"`. The whole string is an even palindrome and it holds `"aba"` twice. So all three cases show up.

After adding the marks, `t = "#a#b#a#a#b#a#"`. It has 2 × 6 + 1 = 13 characters at indices 0 to 12. Real letters sit at the odd indices 1, 3, 5, 7, 9 and 11.

We start with `C = 0` and `R = 0`. Every P value starts at 0.

### Indices 0 to 2

i = 0 is the `#` at the left end. Nothing lies to its left, so P[0] = 0.

i = 1 holds `a`. Here i ≥ R, so we expand from 0. t[0] and t[2] are both `#` and the radius becomes 1. Index −1 is outside, so P[1] = 1. Since 1 + 1 = 2 is more than R = 0, we set C = 1 and R = 2.

i = 2 is a `#`. Now i = R, so there is no mirror to use. We compare t[1] = a with t[3] = b. They differ, so P[2] = 0.

### Index 3 Expands From Scratch

i = 3 holds `b` and i ≥ R = 2. We expand from 0. Three pairs match: t[2] with t[4], t[1] with t[5] and t[0] with t[6]. Index −1 is outside, so P[3] = 3.

3 + 3 = 6 is past R = 2. So C = 3 and R = 6. The palindrome `#a#b#a#` covers indices 0 to 6.

![Indices 0 to 6 of t with i = 3 on b and three matched characters on each side, P3 = 3, C = 3 and R = 6](images/strings-manacher-s-algorithm/07-i3-expand-8e1baa6f.png)

*Index 3 expands from scratch and becomes the new rightmost palindrome.*

### Indices 4 and 5 Use the Mirror

i = 4 is inside because 4 < 6. Its mirror is 2 × 3 − 4 = 2 with P[2] = 0. P[4] starts at min(6 − 4, 0) = 0. Then t[3] = b and t[5] = a differ, so P[4] = 0.

i = 5 has mirror 2 × 3 − 5 = 1 with P[1] = 1. R − i = 6 − 5 = 1, so P[5] starts at min(1, 1) = 1. The mirror reaches the edge, which is the third case. We check past R: t[3] = b and t[7] = a differ. So P[5] = 1.

![Indices 3 to 7 of t with i = 5 on a and radius 1 copied from the mirror. Then b at index 3 and a at index 7 differ, so P5 = 1](images/strings-manacher-s-algorithm/08-i5-edge-8ba4d01f.png)

*Index 5 starts at radius 1 from its mirror and the check past R fails.*

### Index 6 Finds the Whole String

i = 6 is a `#` and i = R = 6. So no mirror is known and we expand from 0. Six pairs match, from t[5] and t[7] out to t[0] and t[12]. The next pair would need index −1, so P[6] = 6.

6 + 6 = 12 is past R = 6. So C = 6 and R = 12. This palindrome is the whole of `t`.

![The string abaaba split into left half aba and right half aba around the centre t6, P6 = 6, C = 6 and R = 12](images/strings-manacher-s-algorithm/09-i6-whole-570ed8b6.png)

*The centre t[6] sits between the two middle letters and covers the whole string.*

### Indices 7 to 12 Mostly Copy

Every index from 7 on is inside because R = 12 is the last index. Each one has a mirror on the left of C = 6.

i = 7 has mirror 5 with P[5] = 1. R − i = 5 and 1 < 5, so this is the second case. P[7] = 1 is copied. The code still makes one comparison of t[5] = a against t[9] = b, and it fails as expected.

![Indices 5 to 8 of t with mirror i' = 5 having P = 1, centre C = 6 and i = 7 copying P = 1 because 1 is less than R − i = 5](images/strings-manacher-s-algorithm/10-i7-mirror-a343adb3.png)

*Index 7 copies its radius from the mirror index 5.*

i = 8 has mirror 4 with P[4] = 0. Since 0 < 4, P[8] = 0 is copied.

i = 9 has mirror 3 with P[3] = 3. R − i is also 3, so this is the third case. P[9] starts at 3. The next pair would need index 13, which is outside `t`. So P[9] = 3.

![Indices 6 to 12 of t with i = 9 on b and radius 3 reaching R = 12, index 13 is outside, so P9 = 3](images/strings-manacher-s-algorithm/11-i9-edge-6adf3a3d.png)

*Index 9 starts at radius 3 and cannot grow past the end of t.*

i = 10 has mirror 2 with P[2] = 0, so P[10] = 0 is copied. i = 11 has mirror 1 with P[1] = 1 and R − i = 1. It starts at 1 and index 13 is outside, so P[11] = 1.

i = 12 equals R, so we start at 0. Index 13 is outside, so P[12] = 0.

### All Steps Together

| i | t[i] | C, R before | Mirror | Start | P[i] | C, R after |
|---|---|---|---|---|---|---|
| 0 | # | 0, 0 | none | 0 | 0 | 0, 0 |
| 1 | a | 0, 0 | none | 0 | 1 | 1, 2 |
| 2 | # | 1, 2 | none | 0 | 0 | 1, 2 |
| 3 | b | 1, 2 | none | 0 | 3 | 3, 6 |
| 4 | # | 3, 6 | 2 | 0 | 0 | 3, 6 |
| 5 | a | 3, 6 | 1 | 1 | 1 | 3, 6 |
| 6 | # | 3, 6 | none | 0 | **6** | 6, 12 |
| 7 | a | 6, 12 | 5 | 1 | 1 | 6, 12 |
| 8 | # | 6, 12 | 4 | 0 | 0 | 6, 12 |
| 9 | b | 6, 12 | 3 | 3 | 3 | 6, 12 |
| 10 | # | 6, 12 | 2 | 0 | 0 | 6, 12 |
| 11 | a | 6, 12 | 1 | 1 | 1 | 6, 12 |
| 12 | # | 6, 12 | none | 0 | 0 | 6, 12 |

The final array is `P = [0, 1, 0, 3, 0, 1, 6, 1, 0, 3, 0, 1, 0]`. The largest value is **6** at index 6.

The length is P[6] = 6 and the start is (6 − 6) / 2 = 0. So the answer is `s[0..5]` = **"abaaba"**, the whole string.

![The largest radius P6 = 6 gives start (6 − 6) / 2 = 0 and length 6, so the answer is s0..5 = abaaba](images/strings-manacher-s-algorithm/12-answer-3c920424.png)

*The largest radius turns back into the substring abaaba.*

Notice where the work went. Only i = 1, 3 and 6 grew by comparing letters. Every other index took its start from the mirror or from 0 and then stopped after at most one comparison.

## 7. Code Implementation

`longestPalindrome` takes a string s and returns its longest palindromic substring. It builds `t`, fills P with the mirror rule and then turns the largest radius back into a substring of s.

C# uses PascalCase names and Python uses snake_case names. The logic is the same in all five languages.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

string longestPalindrome(const string& s) {
    if (s.empty()) return "";
    string t = "#";
    for (char c : s) {
        t += c;
        t += '#';
    }
    int n = (int)t.size();
    vector<int> P(n, 0);
    int C = 0, R = 0;
    for (int i = 0; i < n; i++) {
        if (i < R) {
            int mirror = 2 * C - i;
            P[i] = min(R - i, P[mirror]);
        }
        while (i - P[i] - 1 >= 0 && i + P[i] + 1 < n &&
               t[i - P[i] - 1] == t[i + P[i] + 1]) {
            P[i]++;
        }
        if (i + P[i] > R) {
            C = i;
            R = i + P[i];
        }
    }
    int maxLen = 0, centerIndex = 0;
    for (int i = 0; i < n; i++) {
        if (P[i] > maxLen) {
            maxLen = P[i];
            centerIndex = i;
        }
    }
    int start = (centerIndex - maxLen) / 2;
    return s.substr(start, maxLen);
}

int main() {
    cout << "longestPalindrome(\"babad\") = " << longestPalindrome("babad") << "\n";
    cout << "longestPalindrome(\"cbbd\") = " << longestPalindrome("cbbd") << "\n";
    cout << "longestPalindrome(\"abaaba\") = " << longestPalindrome("abaaba") << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static String longestPalindrome(String s) {
        if (s.isEmpty()) return "";
        StringBuilder tb = new StringBuilder("#");
        for (char c : s.toCharArray()) {
            tb.append(c).append('#');
        }
        String t = tb.toString();
        int n = t.length();
        int[] P = new int[n];
        int C = 0, R = 0;
        for (int i = 0; i < n; i++) {
            if (i < R) {
                int mirror = 2 * C - i;
                P[i] = Math.min(R - i, P[mirror]);
            }
            while (i - P[i] - 1 >= 0 && i + P[i] + 1 < n &&
                   t.charAt(i - P[i] - 1) == t.charAt(i + P[i] + 1)) {
                P[i]++;
            }
            if (i + P[i] > R) {
                C = i;
                R = i + P[i];
            }
        }
        int maxLen = 0, centerIndex = 0;
        for (int i = 0; i < n; i++) {
            if (P[i] > maxLen) {
                maxLen = P[i];
                centerIndex = i;
            }
        }
        int start = (centerIndex - maxLen) / 2;
        return s.substring(start, start + maxLen);
    }

    public static void main(String[] args) {
        System.out.println("longestPalindrome(\"babad\") = " + longestPalindrome("babad"));
        System.out.println("longestPalindrome(\"cbbd\") = " + longestPalindrome("cbbd"));
        System.out.println("longestPalindrome(\"abaaba\") = " + longestPalindrome("abaaba"));
    }
}
```

**python**

```python
def longest_palindrome(s):
    if not s:
        return ""
    t = "#" + "#".join(s) + "#"
    n = len(t)
    P = [0] * n
    C, R = 0, 0
    for i in range(n):
        if i < R:
            mirror = 2 * C - i
            P[i] = min(R - i, P[mirror])
        while i - P[i] - 1 >= 0 and i + P[i] + 1 < n and t[i - P[i] - 1] == t[i + P[i] + 1]:
            P[i] += 1
        if i + P[i] > R:
            C, R = i, i + P[i]
    max_len, center_index = 0, 0
    for i in range(n):
        if P[i] > max_len:
            max_len = P[i]
            center_index = i
    start = (center_index - max_len) // 2
    return s[start:start + max_len]


if __name__ == "__main__":
    print('longest_palindrome("babad") =', longest_palindrome("babad"))
    print('longest_palindrome("cbbd") =', longest_palindrome("cbbd"))
    print('longest_palindrome("abaaba") =', longest_palindrome("abaaba"))
```

**csharp**

```csharp
using System;

class Program
{
    static string LongestPalindrome(string s)
    {
        if (s.Length == 0) return "";
        var tb = new System.Text.StringBuilder("#");
        foreach (char c in s)
        {
            tb.Append(c).Append('#');
        }
        string t = tb.ToString();
        int n = t.Length;
        int[] P = new int[n];
        int C = 0, R = 0;
        for (int i = 0; i < n; i++)
        {
            if (i < R)
            {
                int mirror = 2 * C - i;
                P[i] = Math.Min(R - i, P[mirror]);
            }
            while (i - P[i] - 1 >= 0 && i + P[i] + 1 < n &&
                   t[i - P[i] - 1] == t[i + P[i] + 1])
            {
                P[i]++;
            }
            if (i + P[i] > R)
            {
                C = i;
                R = i + P[i];
            }
        }
        int maxLen = 0, centerIndex = 0;
        for (int i = 0; i < n; i++)
        {
            if (P[i] > maxLen)
            {
                maxLen = P[i];
                centerIndex = i;
            }
        }
        int start = (centerIndex - maxLen) / 2;
        return s.Substring(start, maxLen);
    }

    static void Main()
    {
        Console.WriteLine("LongestPalindrome(\"babad\") = " + LongestPalindrome("babad"));
        Console.WriteLine("LongestPalindrome(\"cbbd\") = " + LongestPalindrome("cbbd"));
        Console.WriteLine("LongestPalindrome(\"abaaba\") = " + LongestPalindrome("abaaba"));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func longestPalindrome(s string) string {
	if len(s) == 0 {
		return ""
	}
	var tb strings.Builder
	tb.WriteByte('#')
	for i := 0; i < len(s); i++ {
		tb.WriteByte(s[i])
		tb.WriteByte('#')
	}
	t := tb.String()
	n := len(t)
	P := make([]int, n)
	C, R := 0, 0
	for i := 0; i < n; i++ {
		if i < R {
			mirror := 2*C - i
			P[i] = min(R-i, P[mirror])
		}
		for i-P[i]-1 >= 0 && i+P[i]+1 < n &&
			t[i-P[i]-1] == t[i+P[i]+1] {
			P[i]++
		}
		if i+P[i] > R {
			C = i
			R = i + P[i]
		}
	}
	maxLen, centerIndex := 0, 0
	for i := 0; i < n; i++ {
		if P[i] > maxLen {
			maxLen = P[i]
			centerIndex = i
		}
	}
	start := (centerIndex - maxLen) / 2
	return s[start : start+maxLen]
}

func main() {
	fmt.Println(`longestPalindrome("babad") =`, longestPalindrome("babad"))
	fmt.Println(`longestPalindrome("cbbd") =`, longestPalindrome("cbbd"))
	fmt.Println(`longestPalindrome("abaaba") =`, longestPalindrome("abaaba"))
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- An empty string returns `""` at once because there is nothing to search.
- `t` starts with `#` and then gets each letter followed by `#`. Its length is 2n + 1.
- When `i < R` the mirror is `2 * C − i` and P[i] starts at `min(R − i, P[mirror])`. Otherwise it stays 0.
- The `while` loop compares the two characters just outside the current radius. Both bounds are checked first, so it never reads past either end of `t`.
- If `i + P[i] > R`, this palindrome becomes the new rightmost one and C and R move to it.
- The last loop finds the largest P value. Then `start = (centerIndex − maxLen) / 2` and the length `maxLen` give the answer in s.
- `longestPalindrome("abaaba")` returns `"abaaba"` like the dry run. `"babad"` gives `"bab"` and `"cbbd"` gives `"bb"`.

## 8. Time and Space Complexity

The `while` loop inside the `for` loop looks like O(n²). It is really O(n), and R is the reason.

| Approach | Time | Space | Why |
|---|---|---|---|
| Brute force | O(n³) | O(1) | n² / 2 substrings and up to n checks each |
| Dynamic programming | O(n²) | O(n²) | One table cell per substring |
| Expand around centre | O(n²) | O(1) | 2n − 1 centres and up to n steps each |
| Manacher's algorithm | **O(n)** | O(n) | R only moves right and t has 2n + 1 cells |

Every comparison that matches grows a palindrome past the old R. So each match pushes R right by at least one when C and R are updated. R never moves back and stops at the last index of `t`. That allows at most 2n matches in the whole run.

Each index also has at most one comparison that fails, the one that ends its loop. That adds at most 2n + 1 more. So the total work is O(n).

The dry run shows it. Over 13 indices there were 10 matches and 6 failed comparisons, only 16 in all.

Space is O(n) for the string `t` and the array P. Each has 2n + 1 cells.

## 9. Common Mistakes

These are the bugs that show up most often in Manacher's algorithm.

- **Skipping the # marks.** Without them even palindromes have no single centre and the mirror rule breaks. Fix: always build `t` first.
- **Wrong conversion back to s.** Using `i / 2` as the start or `P[i] / 2` as the length. Fix: the length is `P[i]` and the start is `(i − P[i]) / 2`.
- **Copying P[i'] when it reaches R.** The mirror only promises letters up to R. Fix: start at `min(R − i, P[i'])` and keep expanding past R.
- **Forgetting to update C and R.** Later indices then miss the mirror and the run slides back to O(n²). Fix: after each i, move C and R when `i + P[i] > R`.
- **Reading outside t.** The expand loop compares `t[i − P[i] − 1]` and `t[i + P[i] + 1]`. Fix: check `i − P[i] − 1 ≥ 0` and `i + P[i] + 1 < n` before comparing.
- **Using it for subsequences.** Manacher's algorithm works on substrings only. Fix: if the question allows gaps, use dynamic programming instead.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks about **palindromic substrings**, which are parts with no gaps.
- It wants the **longest** one or the **count** of them.
- The string is long, about 10⁵ characters or more. Then O(n²) is too slow.
- You need palindrome facts for every centre at once and not just one answer.

![Decision chart: if the problem is about palindromic substrings and n is about 1000 or less use expand around centre, otherwise use Manacher's algorithm](images/strings-manacher-s-algorithm/13-when-to-use-f27ddb5d.png)

*First check for palindromic substrings, then check how big n is.*

### Classic Problems

- Longest Palindromic Substring, LeetCode 5 (the example above)
- Palindromic Substrings, LeetCode 647: add `(P[i] + 1) / 2` with whole number division for every i. For `"abaaba"` this gives 11.
- Shortest Palindrome, LeetCode 214: the longest palindromic prefix is the largest P[i] with `i − P[i] = 0`. KMP also solves it.
- Maximum Product of the Length of Two Palindromic Substrings, LeetCode 1960 (uses the odd palindromes from Manacher's algorithm)
- Not a fit: Longest Palindromic Subsequence, LeetCode 516. It allows gaps, so it needs dynamic programming.

## 11. Key Takeaways

- Manacher's algorithm finds the longest palindromic substring in O(n) time and O(n) space.
- Adding # between letters and at both ends makes every palindrome odd, so one kind of centre is enough.
- P[i] is the radius at index i of t. The palindrome in s has length P[i] and starts at (i − P[i]) / 2.
- C and R track the palindrome that reaches furthest right. Inside it P[i] starts at min(R − i, P[i']) with i' = 2 × C − i.
- Only letters past R are compared fresh, and R never moves back. That keeps the total work linear.
- Use it for palindromic substring questions when O(n²) is too slow. It does not solve subsequence problems.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Longest Palindromic Substring](https://leetcode.com/problems/longest-palindromic-substring/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/longest-palindromic-substring.md) |
| 2 | [Palindromic Substrings](https://leetcode.com/problems/palindromic-substrings/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/palindromic-substrings.md) |
