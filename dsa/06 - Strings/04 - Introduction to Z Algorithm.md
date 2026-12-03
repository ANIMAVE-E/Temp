# Introduction to Z Algorithm

*Strings › Z Algorithm*

> Learn how the Z array measures prefix matches at every position of a string in linear time, and how to use it for fast pattern matching

Source: https://algorithmxlr8.io/dsa-topic/strings-z-algorithm

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/strings-z-algorithm-97483d421b5da9b852dc.mp4)

[![Video lesson](images/strings-z-algorithm/video-poster.webp)](https://media.algorithmxlr8.io/dsa/strings-z-algorithm-97483d421b5da9b852dc.mp4)

## Introduction

The **Z algorithm** finds, for every position of a string, how many characters starting there match the start of the string. These lengths form the **Z array**, and the algorithm builds it in O(n) time.

Think of a song with a chorus. Once you know the chorus, you recognise it the moment it comes back. You do not listen to it note by note again. The Z algorithm works the same way: when part of a string repeats its beginning, it reuses what it already learned.

The Z array is one of the simplest tools for exact string matching. It finds every place a pattern appears in a text in O(n + m) time, the same as KMP. It also answers questions about repeats and borders of a string, which show up often in interviews.

In this doc you will learn what the Z array means and why the naive way is slow. Then comes the Z box idea that makes it linear and a full dry run. Last come the code in five languages and how to search for a pattern with it.

![String aabxaabxy where the four characters at indices 4 to 7 equal the prefix aabx and the match stops at index 8, so z4 is 4](images/strings-z-algorithm/01-overview-e8ca255b.png)

*At index 4 the next 4 characters repeat the prefix aabx, so z[4] = 4.*

## 1. The Problem It Solves

A **prefix** of a string is a part that starts at index 0. For example `aab` is a prefix of `aabxaabxy`.

The problem is this. For every index `i`, find the length of the longest substring that starts at `i` and is also a prefix of the string. That length is `z[i]`, and the list of all of them is the **Z array**.

Put simply, `z[i]` counts how many characters starting at `i` line up with the characters starting at index 0. Here is the full Z array of `S = aabxaabxy`.

| i | S[i] | z[i] | Why |
|---|---|---|---|
| 0 | a | 0 | set to 0 by convention |
| 1 | a | 1 | a matches, then b ≠ a |
| 2 | b | 0 | b ≠ S[0] = a |
| 3 | x | 0 | x ≠ a |
| 4 | a | **4** | aabx matches, then y ≠ a |
| 5 | a | 1 | a matches, then b ≠ a |
| 6 | b | 0 | b ≠ a |
| 7 | x | 0 | x ≠ a |
| 8 | y | 0 | y ≠ a |

`z[0]` would compare the whole string with itself, which tells us nothing. So we set it to 0. Some books set it to n instead. Either is fine as long as you never use it.

### The naive way

The first idea is simple. For each `i`, start a counter `k` at 0 and compare `S[k]` with `S[i + k]` until they differ or the string ends.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

vector<int> zFunctionNaive(const string& s) {
    int n = s.size();
    vector<int> z(n, 0);
    for (int i = 1; i < n; i++) {
        int k = 0;
        while (i + k < n && s[k] == s[i + k]) {
            k++;
        }
        z[i] = k;
    }
    return z;
}

int main() {
    vector<int> z = zFunctionNaive("aabxaabxy");
    cout << "z =";
    for (int x : z) {
        cout << " " << x;
    }
    cout << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int[] zFunctionNaive(String s) {
        int n = s.length();
        int[] z = new int[n];
        for (int i = 1; i < n; i++) {
            int k = 0;
            while (i + k < n && s.charAt(k) == s.charAt(i + k)) {
                k++;
            }
            z[i] = k;
        }
        return z;
    }

    public static void main(String[] args) {
        int[] z = zFunctionNaive("aabxaabxy");
        StringBuilder sb = new StringBuilder("z =");
        for (int x : z) {
            sb.append(" ").append(x);
        }
        System.out.println(sb);
    }
}
```

**python**

```python
def z_function_naive(s):
    n = len(s)
    z = [0] * n
    for i in range(1, n):
        k = 0
        while i + k < n and s[k] == s[i + k]:
            k += 1
        z[i] = k
    return z


if __name__ == "__main__":
    z = z_function_naive("aabxaabxy")
    print("z =", *z)
```

**csharp**

```csharp
using System;

class Program
{
    static int[] ZFunctionNaive(string s)
    {
        int n = s.Length;
        int[] z = new int[n];
        for (int i = 1; i < n; i++)
        {
            int k = 0;
            while (i + k < n && s[k] == s[i + k])
            {
                k++;
            }
            z[i] = k;
        }
        return z;
    }

    static void Main()
    {
        int[] z = ZFunctionNaive("aabxaabxy");
        Console.WriteLine("z = " + string.Join(" ", z));
    }
}
```

**go**

```go
package main

import "fmt"

func zFunctionNaive(s string) []int {
	n := len(s)
	z := make([]int, n)
	for i := 1; i < n; i++ {
		k := 0
		for i+k < n && s[k] == s[i+k] {
			k++
		}
		z[i] = k
	}
	return z
}

func main() {
	z := zFunctionNaive("aabxaabxy")
	fmt.Print("z =")
	for _, x := range z {
		fmt.Print(" ", x)
	}
	fmt.Println()
}
```

It prints `z = 0 1 0 0 4 1 0 0 0`, the same as the table.

### Why the naive way is slow

Every index starts comparing from scratch. Take a string of one repeated letter, `aaaaaaaa` with n = 8. At every index the match runs all the way to the end.

![Naive comparisons on aaaaaaaa: 7 at i = 1, 6 at i = 2, then 5, 4, 3 and 2, and 1 at i = 7, for 28 in total](images/strings-z-algorithm/02-naive-0c10d0df.png)

*Each index starts again from scratch: 7 + 6 + ... + 1 = 28 comparisons.*

That is 7 + 6 + 5 + 4 + 3 + 2 + 1 = 28 comparisons. In general it is about n²/2, so the naive way is **O(n²)**. For n = 100,000 that is about 5 billion comparisons.

Most of those comparisons look at characters we already matched for an earlier index. The Z algorithm removes that repeated work.

## 2. The Core Idea

Say an earlier index found a long match. The stretch `S[l..r − 1]` equals the prefix `S[0..r − l − 1]`. We call this stretch the **Z box**.

`l` is where the box starts. `r` is the first index after the box, so `r` itself is not inside it. We always keep the box that reaches furthest to the right.

Take `S = aaaabaaaab`. At index 5 the next 5 characters `aaaab` equal the whole prefix of length 5. So the Z box is l = 5 and r = 10, and `S[5..9]` is an exact copy of `S[0..4]`.

![String aaaabaaaab with the Z box from l = 5 to index 9, index 6 inside the box highlighted with its mirror index 1 in the prefix](images/strings-z-algorithm/03-core-idea-879bbaa8.png)

*Inside the box, index 6 sits exactly where index 1 sits in the prefix.*

Now look at index 6, which is inside the box. The box is a copy of the prefix, so the text from index 6 looks exactly like the text from index 6 − 5 = 1, at least until the box ends.

We already know `z[1] = 3`. So `z[6]` is at least 3 before we compare a single character.

> 💡 **If i is inside the Z box, z[i] starts at min(r − i, z[i − l]) instead of 0.** Then compare only the characters after that point.

Why the min? The copy is only guaranteed up to `r`. If `z[i − l]` reaches past the end of the box, the characters after `r` were never checked. So we trust at most `r − i` characters and compare the rest.

Why is this fast? A comparison that succeeds always pushes the match past `r`, and then the box moves there. `r` only moves right and stops at n. So the whole run makes at most n successful comparisons.

## 3. How It Works

We walk `i` from 1 to n − 1. We keep the Z array `z` and the current Z box `[l, r)`, the match found so far that reaches furthest right. At the start l = r = 0, an empty box.

![Flow for each index: if i is inside the box start at min(r − i, zi − l), else start at 0, then extend while characters match, then move the box if the match passes r](images/strings-z-algorithm/04-decision-cd90a077.png)

*Pick a start value, extend while characters match, then update the box.*

### The three cases

- **Case 1, i is outside the box** (`i ≥ r`). Nothing is known yet. Start at 0 and compare character by character, like the naive way.
- **Case 2, inside and the copy fits** (`i < r` and `z[i − l] < r − i`). The answer is exactly `z[i − l]`. The next comparison is sure to fail because it repeats the mismatch that stopped the match at `i − l`.
- **Case 3, inside and the copy reaches the box end** (`i < r` and `z[i − l] ≥ r − i`). Trust only `r − i` characters. Start there and compare beyond `r`.

After the comparisons, check whether the match passes the box end (`i + z[i] > r`). If it does, it becomes the new box: `l = i` and `r = i + z[i]`.

| Case | Condition | Start value | Comparisons |
|---|---|---|---|
| 1 | i ≥ r | 0 | from scratch |
| 2 | i < r and z[i − l] < r − i | z[i − l] | one, sure to fail |
| 3 | i < r and z[i − l] ≥ r − i | r − i | from r onwards |

### Why case 3 needs the cap

In `aaaabaaaab`, index 1 gives `z[1] = 3` and the box l = 1, r = 4. At `i = 2` we have `z[i − l] = z[1] = 3`. But only `r − i = 2` cells, index 2 and index 3, are inside the box.

![Box from l = 1 to r = 4 on aaaabaaaab with i = 2. Indices 2 and 3 are known and index 4 is outside the box. So z2 starts at 2 and the check at index 4 fails](images/strings-z-algorithm/05-cap-87147f64.png)

*Only r − i = 2 characters are known, so z[2] starts at 2, not 3.*

Copying 3 would claim that `S[4]` matches `S[2]`. But `S[4] = b` was never inside the box. So we start at 2 and compare `S[2] = a` with `S[4] = b`. They differ, and `z[2] = 2` is the correct answer.

> **Note:** In code, cases 2 and 3 are one line: `z[i] = min(r − i, z[i − l])`. The same `while` loop then handles all three cases.

## 4. Step by Step Example

Let us build the Z array of `S = aaaabaaaab` with n = 10. We start with l = 0 and r = 0, and `z` filled with 0.

### Index 1 from scratch

`i = 1` is not inside the box because 1 ≥ 0. Compare from 0: `S[1..3] = aaa` matches `S[0..2]`. Then `S[4] = b` ≠ `S[3] = a`. So `z[1] = 3` after 4 comparisons.

1 + 3 = 4 is greater than r = 0, so the box becomes l = 1 and r = 4.

![Index 1: indices 1 to 3 match the prefix and index 4 is a mismatch, so z1 is 3 and the box becomes l = 1, r = 4](images/strings-z-algorithm/06-dry-i1-be4d7775.png)

*z[1] = 3 after 4 comparisons, and the box becomes [1, 4).*

### Indices 2 and 3 reuse with a cap

`i = 2` is inside the box. min(r − i, z[1]) = min(2, 3) = 2, so start at 2. One comparison, `S[2] = a` against `S[4] = b`, fails. So `z[2] = 2`.

`i = 3` is inside too. min(4 − 3, z[2]) = min(1, 2) = 1. One comparison, `S[1] = a` against `S[4] = b`, fails. So `z[3] = 1`. Neither match passes r = 4, so the box stays.

### Indices 4 and 5 from scratch

`i = 4` is not inside the box because 4 ≥ 4. `S[4] = b` ≠ `S[0] = a` at once, so `z[4] = 0`.

`i = 5` is outside too. All 5 characters `aaaab` match the prefix and the string ends. So `z[5] = 5` after 5 comparisons. 5 + 5 = 10 is greater than 4, so the box becomes l = 5 and r = 10.

![Index 5: the five characters aaaab at indices 5 to 9 match the prefix aaaab, so z5 is 5 and the box becomes l = 5, r = 10](images/strings-z-algorithm/07-dry-i5-1a7361f3.png)

*z[5] = 5 reaches the end, and the box becomes [5, 10).*

### Indices 6 to 9 copy from the prefix

`i = 6` is inside the box. min(10 − 6, z[1]) = min(4, 3) = 3. This is case 2. One comparison, `S[3] = a` against `S[9] = b`, fails. So `z[6] = 3`.

![Index 6 inside the box 5, 10): indices 6 to 8 copied from z1 and the single check at index 9 fails, so z6 is 3](images/strings-z-algorithm/08-dry-i6-51341604.png)

*z[6] copies z[1] = 3 and one check confirms it.*

The rest work the same way. `z[7]` = min(3, z[2]) = 2 and `z[8]` = min(2, z[3]) = 1. Then `z[9]` = min(1, z[4]) = 0. Each one costs a single failed comparison.

| i | Inside box? | Start value | Comparisons | z[i] | Box [l, r) |
|---|---|---|---|---|---|
| 1 | no | 0 | 4 | 3 | [1, 4) |
| 2 | yes | min(2, 3) = 2 | 1 | 2 | [1, 4) |
| 3 | yes | min(1, 2) = 1 | 1 | 1 | [1, 4) |
| 4 | no | 0 | 1 | 0 | [1, 4) |
| 5 | no | 0 | 5 | 5 | [5, 10) |
| 6 | yes | min(4, 3) = 3 | 1 | 3 | [5, 10) |
| 7 | yes | min(3, 2) = 2 | 1 | 2 | [5, 10) |
| 8 | yes | min(2, 1) = 1 | 1 | 1 | [5, 10) |
| 9 | yes | min(1, 0) = 0 | 1 | 0 | [5, 10) |

![Final Z array of aaaabaaaab: 0 3 2 1 0 5 3 2 1 0, with indices 1, 4 and 5 found by comparing and the others reused from earlier values](images/strings-z-algorithm/09-final-a14a4c77.png)

*The final Z array: only indices 1, 4 and 5 needed real matching work.*

The Z array is **[0, 3, 2, 1, 0, 5, 3, 2, 1, 0]**. The algorithm made 16 comparisons. The naive way makes 25 on the same string, and the gap grows with n.

## 5. Pattern Matching With the Z Array

The main use of the Z array is to find every place a **pattern** P of length m appears in a **text** T of length n. We glue them into one string with a separator between them: `combined = P + "#" + T`.

The **separator** is a character that appears in neither P nor T. Here it is `#`. Now build the Z array of `combined`.

Take an index `i` inside the text part. If `z[i] = m`, the m characters starting there equal the prefix of length m, and that prefix is exactly P. So every such index is a match.

The separator also stops a match from growing longer than m. No character in T can equal `#`, so the test is simply `z[i] == m`.

### Example

Take P = `ab` with m = 2 and T = `aabab`. Then combined = `ab#aabab`, of length 2 + 1 + 5 = 8.

![Combined string ab#aabab with its Z values 0 0 0 1 2 0 2 0, where z equals the pattern length 2 at indices 4 and 6](images/strings-z-algorithm/10-combined-b8acb103.png)

*z = 2 at indices 4 and 6, so the pattern starts at text indices 1 and 3.*

`z` equals 2 at index 4 and at index 6. The text starts at index m + 1 = 3 of `combined`, so subtract 3. The matches are at text indices **1 and 3**. Check: `T[1..2] = ab` and `T[3..4] = ab`.

> **Note:** No safe separator? Build the Z array of P + T without one. Every index i ≥ m with z[i] ≥ m is a match at text index i − m. The test uses ≥ instead of == here.

## 6. Code Implementation

`zFunction` returns the Z array of a string in O(n). `searchPattern` returns every index in `text` where `pattern` starts. It uses the Z array of `pattern + "#" + text`.

C# uses PascalCase names and Python uses snake_case names. `searchPattern` assumes the pattern is not empty and that `#` appears in neither string.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

vector<int> zFunction(const string& s) {
    int n = s.size();
    vector<int> z(n, 0);
    int l = 0, r = 0;
    for (int i = 1; i < n; i++) {
        if (i < r) {
            z[i] = min(r - i, z[i - l]);
        }
        while (i + z[i] < n && s[z[i]] == s[i + z[i]]) {
            z[i]++;
        }
        if (i + z[i] > r) {
            l = i;
            r = i + z[i];
        }
    }
    return z;
}

vector<int> searchPattern(const string& pattern, const string& text) {
    string combined = pattern + "#" + text;
    vector<int> z = zFunction(combined);
    int patLen = pattern.size();
    vector<int> matches;
    for (int i = patLen + 1; i < (int)combined.size(); i++) {
        if (z[i] == patLen) {
            matches.push_back(i - patLen - 1);
        }
    }
    return matches;
}

int main() {
    vector<int> z = zFunction("aaaabaaaab");
    cout << "z =";
    for (int x : z) {
        cout << " " << x;
    }
    cout << endl;
    vector<int> matches = searchPattern("ab", "aabab");
    cout << "matches =";
    for (int x : matches) {
        cout << " " << x;
    }
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] zFunction(String s) {
        int n = s.length();
        int[] z = new int[n];
        int l = 0, r = 0;
        for (int i = 1; i < n; i++) {
            if (i < r) {
                z[i] = Math.min(r - i, z[i - l]);
            }
            while (i + z[i] < n && s.charAt(z[i]) == s.charAt(i + z[i])) {
                z[i]++;
            }
            if (i + z[i] > r) {
                l = i;
                r = i + z[i];
            }
        }
        return z;
    }

    static List<Integer> searchPattern(String pattern, String text) {
        String combined = pattern + "#" + text;
        int[] z = zFunction(combined);
        int patLen = pattern.length();
        List<Integer> matches = new ArrayList<>();
        for (int i = patLen + 1; i < combined.length(); i++) {
            if (z[i] == patLen) {
                matches.add(i - patLen - 1);
            }
        }
        return matches;
    }

    public static void main(String[] args) {
        int[] z = zFunction("aaaabaaaab");
        StringBuilder sb = new StringBuilder("z =");
        for (int x : z) {
            sb.append(" ").append(x);
        }
        System.out.println(sb);
        StringBuilder mb = new StringBuilder("matches =");
        for (int x : searchPattern("ab", "aabab")) {
            mb.append(" ").append(x);
        }
        System.out.println(mb);
    }
}
```

**python**

```python
def z_function(s):
    n = len(s)
    z = [0] * n
    l, r = 0, 0
    for i in range(1, n):
        if i < r:
            z[i] = min(r - i, z[i - l])
        while i + z[i] < n and s[z[i]] == s[i + z[i]]:
            z[i] += 1
        if i + z[i] > r:
            l, r = i, i + z[i]
    return z


def search_pattern(pattern, text):
    combined = pattern + "#" + text
    z = z_function(combined)
    pat_len = len(pattern)
    matches = []
    for i in range(pat_len + 1, len(combined)):
        if z[i] == pat_len:
            matches.append(i - pat_len - 1)
    return matches


if __name__ == "__main__":
    print("z =", *z_function("aaaabaaaab"))
    print("matches =", *search_pattern("ab", "aabab"))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[] ZFunction(string s)
    {
        int n = s.Length;
        int[] z = new int[n];
        int l = 0, r = 0;
        for (int i = 1; i < n; i++)
        {
            if (i < r)
            {
                z[i] = Math.Min(r - i, z[i - l]);
            }
            while (i + z[i] < n && s[z[i]] == s[i + z[i]])
            {
                z[i]++;
            }
            if (i + z[i] > r)
            {
                l = i;
                r = i + z[i];
            }
        }
        return z;
    }

    static List<int> SearchPattern(string pattern, string text)
    {
        string combined = pattern + "#" + text;
        int[] z = ZFunction(combined);
        int patLen = pattern.Length;
        List<int> matches = new List<int>();
        for (int i = patLen + 1; i < combined.Length; i++)
        {
            if (z[i] == patLen)
            {
                matches.Add(i - patLen - 1);
            }
        }
        return matches;
    }

    static void Main()
    {
        int[] z = ZFunction("aaaabaaaab");
        Console.WriteLine("z = " + string.Join(" ", z));
        List<int> matches = SearchPattern("ab", "aabab");
        Console.WriteLine("matches = " + string.Join(" ", matches));
    }
}
```

**go**

```go
package main

import "fmt"

func zFunction(s string) []int {
	n := len(s)
	z := make([]int, n)
	l, r := 0, 0
	for i := 1; i < n; i++ {
		if i < r {
			z[i] = min(r-i, z[i-l])
		}
		for i+z[i] < n && s[z[i]] == s[i+z[i]] {
			z[i]++
		}
		if i+z[i] > r {
			l = i
			r = i + z[i]
		}
	}
	return z
}

func searchPattern(pattern, text string) []int {
	combined := pattern + "#" + text
	z := zFunction(combined)
	patLen := len(pattern)
	matches := []int{}
	for i := patLen + 1; i < len(combined); i++ {
		if z[i] == patLen {
			matches = append(matches, i-patLen-1)
		}
	}
	return matches
}

func main() {
	fmt.Print("z =")
	for _, x := range zFunction("aaaabaaaab") {
		fmt.Print(" ", x)
	}
	fmt.Println()
	fmt.Print("matches =")
	for _, x := range searchPattern("ab", "aabab") {
		fmt.Print(" ", x)
	}
	fmt.Println()
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- `l` and `r` start at 0, an empty box. So `i = 1` always begins in case 1.
- `if (i < r)` covers cases 2 and 3. `min(r − i, z[i − l])` copies the known part and caps it at the box end.
- The `while` loop is the only place characters are compared. It checks `i + z[i] < n` first, so it never reads past the end.
- `if (i + z[i] > r)` moves the box only when the new match reaches further right. So `r` never moves back.
- In `searchPattern` the loop starts at `patLen + 1`, the first text index. `i − patLen − 1` turns a combined index back into a text index.
- The program prints `z = 0 3 2 1 0 5 3 2 1 0` and `matches = 1 3`, the same as the examples above.

## 7. Z Algorithm vs KMP

**KMP** is the other classic linear matcher. It builds the **LPS array** of the pattern. For each index it stores the length of the longest proper prefix that is also a suffix ending there.

Both solve exact matching in O(n + m). They differ in what they store and how they read the text.

| Point | Z algorithm | KMP |
|---|---|---|
| What it stores | z[i], match with the prefix starting at i | lps[i], prefix that ends at i |
| Matching time | O(n + m) | O(n + m) |
| Extra space | O(n + m) for combined and z | O(m) for lps |
| Reads the text | all at once in combined | one character at a time |
| Code | one short loop | build loop and search loop |

Pick the Z algorithm when you want short code, or when the question is about how a string matches its own prefix. Pick KMP when the text is huge or arrives as a stream, because it needs only O(m) extra memory.

## 8. Time and Space Complexity

The Z algorithm has a `while` inside a `for`, which looks like O(n²). It is not, and the reason is the box end `r`.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive Z array | O(n²) | O(n) | each index compares from scratch |
| Z algorithm | O(n) | O(n) | r only moves right, at most n steps |
| Pattern search | O(n + m) | O(n + m) | one Z array of length n + m + 1 |

Each index makes at most one failed comparison, because a failure ends its loop. So failures add up to at most n − 1.

Every successful comparison pushes the match past `r`, and then `r` moves there. `r` only moves right and never passes n. So successes add up to at most n, and the total is under 2n. In the dry run n = 10 and we made 16 comparisons.

Space is O(n) for the Z array. Pattern search also stores the combined string of length n + m + 1, so it uses O(n + m).

## 9. Common Mistakes

These are the bugs beginners hit most often with the Z algorithm.

- **Copying z[i − l] without the cap.** Writing `z[i] = z[i − l]` trusts characters past the box end. On `aaaabaaaab` it gives z[2] = 3 instead of 2. Fix: always use `min(r − i, z[i − l])`.
- **Mixing up whether r is inside the box.** Here `r` is the first index after the box, so the cap is `r − i`. With an inclusive r it becomes `r − i + 1`. Fix: pick one rule and use it in every line.
- **Skipping the while loop after copying.** In case 3 the match can grow past `r`, so you must keep comparing. Fix: always run the same while loop after setting the start value.
- **A missing or bad separator.** Without it a match can run from P into T, and z[i] can be larger than m. Then the test `z[i] == m` misses matches. Fix: use a character that is in neither string, or test `z[i] ≥ m` for i ≥ m.
- **Using z[0].** It is set to 0 by convention and is not a real match length. Fix: start every loop at i = 1 and never read z[0] as an answer.
- **Reading z[i] as yes or no.** A nonzero z[i] only means the first character matched. Fix: a full pattern match needs `z[i] == m`.

## 10. When To Use It

Look for these signals in the problem statement.

- Find every place a pattern appears in a text, exactly, with no wildcards.
- Compare a string with its own beginning: a prefix that appears again, a prefix that is also a suffix, or a block that repeats.
- Limits like n up to 10⁵ or 10⁶, which rule out the O(n × m) or O(n²) check.
- You need a linear matcher and want shorter code than KMP.

![Decision: if the problem is exact matching against a prefix or pattern, use the Z array of P + # + T to search a pattern, otherwise the Z array of the string itself](images/strings-z-algorithm/11-when-to-use-dad7b608.png)

*Search a pattern with P + # + T, or study one string with its own Z array.*

### Classic problems

- Find the Index of the First Occurrence in a String, LeetCode 28 (Z array of P + # + T)
- Repeated String Match, LeetCode 686 (repeat the text, then search for the pattern)
- Shortest Palindrome, LeetCode 214 (Z array of s + # + reverse of s gives the longest palindromic prefix)
- Longest Happy Prefix, LeetCode 1392 (the largest z[i] with i + z[i] = n)
- Sum of Scores of Built Strings, LeetCode 2223 (n plus the sum of the Z array)

## 11. Key Takeaways

- `z[i]` is the length of the longest substring starting at i that is also a prefix of the string. `z[0]` is set to 0.
- The naive way compares from scratch at every index and costs O(n²).
- The Z box [l, r) is the match that reaches furthest right. Inside it the string repeats its prefix, so z[i] starts at min(r − i, z[i − l]).
- The cap r − i matters because characters after r were never checked.
- `r` only moves right, so the Z array takes O(n) time and O(n) space.
- For pattern search, build the Z array of P + # + T. Every i with z[i] = m is a match at text index i − m − 1.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Find the Index of the First Occurrence in a String](https://leetcode.com/problems/find-the-index-of-the-first-occurrence-in-a-string/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/find-the-index-of-the-first-occurrence-in-a-string.md) |
| 2 | [Longest Happy Prefix](https://leetcode.com/problems/longest-happy-prefix/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/longest-happy-prefix.md) |
| 3 | [Sum of Scores of Built Strings](https://leetcode.com/problems/sum-of-scores-of-built-strings/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/sum-of-scores-of-built-strings.md) |
