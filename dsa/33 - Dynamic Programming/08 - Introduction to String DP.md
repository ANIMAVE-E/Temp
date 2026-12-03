# Introduction to String DP

*Dynamic Programming › String DP*

Source: https://algorithmxlr8.io/dsa-topic/dp-string

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-string-ed72785431b7c908557f.mp4)

[![Video lesson](images/dp-string/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-string-ed72785431b7c908557f.mp4)

## Introduction

**String DP** is dynamic programming where the table is indexed by positions in strings. **Dynamic programming** (DP) means you solve each small subproblem once, store its answer in a table and build bigger answers from the stored ones.

Think of the spell checker on your phone. You type "helo" and it suggests "hello". To do that it has to measure how close two words are. It does this by comparing short starting pieces of both words first and then growing them one character at a time.

Questions like longest common subsequence, edit distance and longest palindromic subsequence are asked again and again in interviews. They all use the same table idea. Once you see the pattern you can write the table for a new string question in a few minutes.

By the end of this doc you will be able to define the right `dp[i][j]` for a string problem, fill the table by hand and code it in O(n × m) time.

![String DP splits into two kinds. Two string problems use the first i characters of s1 and the first j characters of s2. One string problems use the substring from i to j](images/dp-string/01-overview-8390d925.png)

*Two strings use prefixes. One string uses substrings from i to j.*

## 1. The Problem It Solves

We will use one problem through most of this doc. Given two strings `s1` and `s2`, find the length of their **longest common subsequence** (LCS).

A **subsequence** is what you get when you delete some characters and keep the rest in the same order. From "ABC" you can get "AC" by deleting B. A **common subsequence** is one that both strings contain.

For `s1 = "ABC"` and `s2 = "AC"` the answer is 2, because "AC" sits inside both. For `s1 = "ACE"` and `s2 = "BD"` the answer is 0, because they share no letter at all.

### The Naive Way

A simple recursion looks at the last characters of both strings. If they are equal we keep that character and shorten both strings. If they are not equal we try two choices. We drop the last character of s1 in one try and the last character of s2 in the other. Then we keep the better result.

![Recursion tree for ACE vs BD. Dropping E gives AC vs BD and dropping D gives ACE vs B. Both of these branches later reach AC vs B](images/dp-string/02-naive-recursion-19bfbfb8.png)

*The pair AC vs B is solved twice in just two levels of the tree.*

### Why the Naive Way Is Slow

Look at the tree for "ACE" and "BD". The pair "AC" vs "B" shows up in two different branches. The recursion solves it from scratch both times. When the same smaller question comes back like this we say the problem has **overlapping subproblems**.

Every mismatch splits into two calls. So the tree can grow to about 2^(m + n) calls, where m and n are the two lengths. For two strings of length 20 that can reach about a trillion calls. Most of them repeat work that was already done.

## 2. The Core Idea

Every call in that tree only ever asks about a **prefix** of s1 and a prefix of s2. A prefix is a starting piece of a string. "AC" is a prefix of "ACE".

A string of length m has only m + 1 prefixes, counting the empty one. So there are only (m + 1) × (n + 1) different questions to answer. For "ACE" and "BD" that is 4 × 3 = 12. We answer each one once and store it in a table.

Each answer depends only on the last characters of the two prefixes. If they match we use both of them. If they do not match we drop one of them and take the better result.

![Decision. If s1i−1 equals s2j−1 then dpij is dpi−1j−1 + 1. Otherwise it is the max of dpi−1j and dpij−1](images/dp-string/03-core-idea-52671db6.png)

*Compare the last characters. Match means diagonal + 1. No match means the better of top and left.*

> 💡 **Define `dp[i][j]` on prefixes, compare the last characters and build each cell from smaller cells that are already filled.**

Why is this correct? If the last characters match, adding that shared character to the best answer of the shorter prefixes can never hurt. If they do not match, at least one of the two last characters cannot be in the common subsequence. So dropping it loses nothing, and we simply try both drops.

This is called **optimal substructure**. The best answer for the full strings is built from best answers for smaller prefixes. Overlapping subproblems plus optimal substructure is exactly when DP works.

## 3. What the Table Represents

For two strings we use a table with m + 1 rows and n + 1 columns. The cell `dp[i][j]` holds the answer for the **first i characters of s1** and the **first j characters of s2**.

![s1 is ABC and s2 is AC. The first 2 characters of s1 are A and B. The first 1 character of s2 is A. So dp21 is the LCS of AB and A, which is 1](images/dp-string/04-prefix-meaning-c4dd169a.png)

*dp[2][1] only looks at AB from s1 and A from s2.*

For example `dp[2][1]` answers the question for "AB" and "A". The common subsequence is "A", so `dp[2][1] = 1`.

### Row i Uses Character i − 1

Row i stands for i characters. The last of those characters is `s1[i − 1]`, because strings start at index 0. So the cell `dp[i][j]` compares `s1[i − 1]` with `s2[j − 1]`, not `s1[i]` with `s2[j]`.

### The Empty Row and Column

Row 0 and column 0 stand for an empty prefix. Here is the table for `s1 = "ACE"` and `s2 = "BD"` before we fill it.

|  | empty | B | D |
|---|---|---|---|
| empty | 0 | 0 | 0 |
| A | 0 | ? | ? |
| C | 0 | ? | ? |
| E | 0 | ? | ? |

These edges are the **base cases**. A string has nothing in common with an empty string, so for LCS they are all 0. In this example every "?" also becomes 0, because no letter of "ACE" appears in "BD".

The answer for the whole strings sits in the bottom right cell `dp[m][n]`.

> **Note:** The base values depend on the problem. In Edit Distance turning i characters into an empty string needs i deletions. So there `dp[i][0] = i` and `dp[0][j] = j`, not 0.

## 4. The Key Decision at Every Cell

Each cell reads at most three neighbours. All three are smaller prefixes, so they are already filled when we reach the cell.

![dpij reads the diagonal dpi−1j−1 when the characters match, the top dpi−1j to drop the s1 character and the left dpij−1 to drop the s2 character](images/dp-string/05-cell-neighbours-b8e4759b.png)

*Diagonal uses both characters. Top drops one from s1. Left drops one from s2.*

- **Diagonal** `dp[i − 1][j − 1]`: both last characters are used or both are removed.
- **Top** `dp[i − 1][j]`: the last character of s1 is dropped.
- **Left** `dp[i][j − 1]`: the last character of s2 is dropped.

### The LCS Rule

- If `s1[i − 1] == s2[j − 1]` then `dp[i][j] = dp[i − 1][j − 1] + 1`.
- Otherwise `dp[i][j] = max(dp[i − 1][j], dp[i][j − 1])`.

Take `dp[2][2]` for "AB" and "AC". The last characters are B and C. They differ, so we take the bigger of `dp[1][2]` and `dp[2][1]`. Both are 1, so `dp[2][2] = 1`.

### Other Problems Change the Rule

The match or no match question stays the same in every two string problem. What changes is the meaning of the cell and what you do in each case.

| Problem | dp[i][j] means | Match | No match |
|---|---|---|---|
| LCS | longest common subsequence of the prefixes | diagonal + 1 | max(top, left) |
| Edit Distance | fewest edits to turn one prefix into the other | diagonal | 1 + min(top, left, diagonal) |
| Shortest Common Supersequence | shortest string holding both prefixes | diagonal + 1 | 1 + min(top, left) |

> 💡 **Write the meaning of `dp[i][j]` in one sentence first.** Then ask what happens when the last characters match and when they do not. Those two answers are your recurrence.

A **recurrence** is the rule that builds one cell from smaller cells. Add the base cases and the fill order and you have the full solution.

## 5. Step by Step Example

Let us fill the LCS table for `s1 = "ABC"` and `s2 = "AC"`. Here m = 3 and n = 2, so the table has 4 rows and 3 columns. Row 0 and column 0 are already 0.

We fill row 1 first from left to right, then row 2 and then row 3.

### Row 1 for A

`dp[1][1]` compares A with A. They match, so it is `dp[0][0] + 1` = 0 + 1 = 1.

`dp[1][2]` compares A with C. They differ, so it is max(`dp[0][2]`, `dp[1][1]`) = max(0, 1) = 1.

### Row 2 for B

`dp[2][1]` compares B with A. They differ, so it is max(`dp[1][1]`, `dp[2][0]`) = max(1, 0) = 1.

`dp[2][2]` compares B with C. They differ, so it is max(`dp[1][2]`, `dp[2][1]`) = max(1, 1) = 1.

### Row 3 for C

`dp[3][1]` compares C with A. They differ, so it is max(`dp[2][1]`, `dp[3][0]`) = max(1, 0) = 1.

`dp[3][2]` compares C with C. They match, so it is `dp[2][1] + 1` = 1 + 1 = 2.

![dp21 is 1 for AB and A. C equals C, so dp32 is 1 + 1 = 2 for ABC and AC](images/dp-string/06-last-match-cf9253a3.png)

*The last cell takes the diagonal value 1 and adds 1 for the matching C.*

| Step | Cell | Compare | Rule used | Value |
|---|---|---|---|---|
| 1 | dp[1][1] | A and A | match: 0 + 1 | 1 |
| 2 | dp[1][2] | A and C | max(0, 1) | 1 |
| 3 | dp[2][1] | B and A | max(1, 0) | 1 |
| 4 | dp[2][2] | B and C | max(1, 1) | 1 |
| 5 | dp[3][1] | C and A | max(1, 0) | 1 |
| 6 | dp[3][2] | C and C | match: 1 + 1 | **2** |

Here is the full table after the last step.

|  | empty | A | C |
|---|---|---|---|
| empty | 0 | 0 | 0 |
| A | 0 | 1 | 1 |
| B | 0 | 1 | 1 |
| C | 0 | 1 | **2** |

The answer is `dp[3][2]` = **2**. The two matches came from A with A and C with C. B in s1 was skipped.

![A and C are picked from s1 and B is skipped. A and C are picked from s2. The common subsequence is AC with length 2](images/dp-string/07-answer-0b186d24.png)

*The longest common subsequence is AC with length 2.*

We filled 6 cells and each took O(1) work. The naive recursion would have solved some of these pairs many times over.

## 6. Single String Problems

Some questions give you only one string. A common one is the **longest palindromic subsequence** (LPS). A **palindrome** reads the same from both ends, like "ACA".

Here the two indices are both inside the same string. `dp[i][j]` holds the answer for the **substring from index i to index j**, both ends included. The table is n × n and only cells with i ≤ j are used.

![The string ABCA with i at index 0 and j at index 3. The cells B and C at indices 1 and 2 are inside. dp03 is the answer for the substring ABCA](images/dp-string/08-substring-meaning-b6052c35.png)

*dp[i][j] covers the part of the string from i to j.*

### The LPS Rule

Look at the two end characters `s[i]` and `s[j]`.

![Decision. If si equals sj then dpij is 2 + dpi+1j−1. Otherwise it is the max of dpi+1j and dpij−1](images/dp-string/09-lps-rule-a4a97d1b.png)

*Equal ends wrap the inner answer. Different ends drop one end.*

- If `s[i] == s[j]` both ends can wrap the best palindrome inside. So `dp[i][j] = 2 + dp[i + 1][j − 1]`.
- Otherwise one end is not used. So `dp[i][j] = max(dp[i + 1][j], dp[i][j − 1])`.
- Base case: one character is a palindrome of length 1. So `dp[i][i] = 1`.

### Dry Run on ABCA

We fill by substring length. Every substring of length 1 gets 1. Then we do length 2, then 3 and then 4.

| Length | Substring | Ends | Rule used | dp |
|---|---|---|---|---|
| 1 | each single letter | one letter | base case | 1 |
| 2 | AB (0 to 1) | A ≠ B | max(1, 1) | 1 |
| 2 | BC (1 to 2) | B ≠ C | max(1, 1) | 1 |
| 2 | CA (2 to 3) | C ≠ A | max(1, 1) | 1 |
| 3 | ABC (0 to 2) | A ≠ C | max(dp[1][2], dp[0][1]) = max(1, 1) | 1 |
| 3 | BCA (1 to 3) | B ≠ A | max(dp[2][3], dp[1][2]) = max(1, 1) | 1 |
| 4 | ABCA (0 to 3) | A = A | 2 + dp[1][2] = 2 + 1 | **3** |

![In ABCA both ends are A. The inside BC has LPS 1. So dp03 is 2 + 1 = 3](images/dp-string/10-lps-final-7210a153.png)

*The two A ends wrap the inside answer 1, giving 3.*

The answer is `dp[0][3]` = **3**. One such palindrome is "ACA". "ABA" also works.

| i \ j | 0 (A) | 1 (B) | 2 (C) | 3 (A) |
|---|---|---|---|---|
| 0 (A) | 1 | 1 | 1 | **3** |
| 1 (B) | 0 | 1 | 1 | 1 |
| 2 (C) | 0 | 0 | 1 | 1 |
| 3 (A) | 0 | 0 | 0 | 1 |

The zeros below the main diagonal are never read as answers. They stand for i > j, which is not a real substring.

|  | Two string DP | Single string DP |
|---|---|---|
| Table size | (m + 1) × (n + 1) | n × n |
| dp[i][j] covers | first i of s1 and first j of s2 | substring from i to j |
| Base case | empty row and column | single letter dp[i][i] |
| Answer cell | dp[m][n] | dp[0][n − 1] |

## 7. How Filling Direction Changes

A cell can only be filled after every cell it reads. So the fill order comes straight from the recurrence.

![Two strings fill row by row and left to right so top, left and diagonal are ready. One string fills by length 1, then 2, then 3 so the shorter inside substrings are ready](images/dp-string/11-fill-order-ce680282.png)

*Fill in the order that makes every needed cell ready first.*

### Two Strings

`dp[i][j]` reads the top, the left and the diagonal. All three are in an earlier row or an earlier column. So filling **row by row from top to bottom** and left to right inside each row always works.

### One String

`dp[i][j]` reads `dp[i + 1][j − 1]`, `dp[i + 1][j]` and `dp[i][j − 1]`. Each of these is a shorter substring. So we fill **by increasing length**. The code does this with an outer loop over the length.

> **Note:** A common bug is filling a single string table row by row from i = 0. Then `dp[i + 1][...]` is still empty when you read it. Fill by length, or run i from n − 1 down to 0 with j going up from i + 1.

## 8. Code Implementation

`longestCommonSubsequence` fills the two string table and returns `dp[m][n]`. `longestPalindromicSubsequence` fills the single string table by length and returns `dp[0][n − 1]`. The `main` function runs the examples from this doc and prints 2, 0 and 3.

C# uses PascalCase names. Python and Go call the length loop variable `length`, because `len` is a built in function there.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

int longestCommonSubsequence(const string& s1, const string& s2) {
    int m = s1.size();
    int n = s2.size();
    vector<vector<int>> dp(m + 1, vector<int>(n + 1, 0));
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (s1[i - 1] == s2[j - 1]) {
                dp[i][j] = dp[i - 1][j - 1] + 1;
            } else {
                dp[i][j] = max(dp[i - 1][j], dp[i][j - 1]);
            }
        }
    }
    return dp[m][n];
}

int longestPalindromicSubsequence(const string& s) {
    int n = s.size();
    if (n == 0) return 0;
    vector<vector<int>> dp(n, vector<int>(n, 0));
    for (int i = 0; i < n; i++) {
        dp[i][i] = 1;
    }
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            if (s[i] == s[j]) {
                dp[i][j] = 2 + (len == 2 ? 0 : dp[i + 1][j - 1]);
            } else {
                dp[i][j] = max(dp[i + 1][j], dp[i][j - 1]);
            }
        }
    }
    return dp[0][n - 1];
}

int main() {
    cout << longestCommonSubsequence("ABC", "AC") << endl;
    cout << longestCommonSubsequence("ACE", "BD") << endl;
    cout << longestPalindromicSubsequence("ABCA") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int longestCommonSubsequence(String s1, String s2) {
        int m = s1.length();
        int n = s2.length();
        int[][] dp = new int[m + 1][n + 1];
        for (int i = 1; i <= m; i++) {
            for (int j = 1; j <= n; j++) {
                if (s1.charAt(i - 1) == s2.charAt(j - 1)) {
                    dp[i][j] = dp[i - 1][j - 1] + 1;
                } else {
                    dp[i][j] = Math.max(dp[i - 1][j], dp[i][j - 1]);
                }
            }
        }
        return dp[m][n];
    }

    static int longestPalindromicSubsequence(String s) {
        int n = s.length();
        if (n == 0) return 0;
        int[][] dp = new int[n][n];
        for (int i = 0; i < n; i++) {
            dp[i][i] = 1;
        }
        for (int len = 2; len <= n; len++) {
            for (int i = 0; i + len - 1 < n; i++) {
                int j = i + len - 1;
                if (s.charAt(i) == s.charAt(j)) {
                    dp[i][j] = 2 + (len == 2 ? 0 : dp[i + 1][j - 1]);
                } else {
                    dp[i][j] = Math.max(dp[i + 1][j], dp[i][j - 1]);
                }
            }
        }
        return dp[0][n - 1];
    }

    public static void main(String[] args) {
        System.out.println(longestCommonSubsequence("ABC", "AC"));
        System.out.println(longestCommonSubsequence("ACE", "BD"));
        System.out.println(longestPalindromicSubsequence("ABCA"));
    }
}
```

**python**

```python
def longest_common_subsequence(s1, s2):
    m = len(s1)
    n = len(s2)
    dp = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            if s1[i - 1] == s2[j - 1]:
                dp[i][j] = dp[i - 1][j - 1] + 1
            else:
                dp[i][j] = max(dp[i - 1][j], dp[i][j - 1])
    return dp[m][n]


def longest_palindromic_subsequence(s):
    n = len(s)
    if n == 0:
        return 0
    dp = [[0] * n for _ in range(n)]
    for i in range(n):
        dp[i][i] = 1
    for length in range(2, n + 1):
        for i in range(0, n - length + 1):
            j = i + length - 1
            if s[i] == s[j]:
                dp[i][j] = 2 + (0 if length == 2 else dp[i + 1][j - 1])
            else:
                dp[i][j] = max(dp[i + 1][j], dp[i][j - 1])
    return dp[0][n - 1]


if __name__ == "__main__":
    print(longest_common_subsequence("ABC", "AC"))
    print(longest_common_subsequence("ACE", "BD"))
    print(longest_palindromic_subsequence("ABCA"))
```

**csharp**

```csharp
using System;

public class Program
{
    static int LongestCommonSubsequence(string s1, string s2)
    {
        int m = s1.Length;
        int n = s2.Length;
        int[,] dp = new int[m + 1, n + 1];
        for (int i = 1; i <= m; i++)
        {
            for (int j = 1; j <= n; j++)
            {
                if (s1[i - 1] == s2[j - 1])
                {
                    dp[i, j] = dp[i - 1, j - 1] + 1;
                }
                else
                {
                    dp[i, j] = Math.Max(dp[i - 1, j], dp[i, j - 1]);
                }
            }
        }
        return dp[m, n];
    }

    static int LongestPalindromicSubsequence(string s)
    {
        int n = s.Length;
        if (n == 0) return 0;
        int[,] dp = new int[n, n];
        for (int i = 0; i < n; i++)
        {
            dp[i, i] = 1;
        }
        for (int len = 2; len <= n; len++)
        {
            for (int i = 0; i + len - 1 < n; i++)
            {
                int j = i + len - 1;
                if (s[i] == s[j])
                {
                    dp[i, j] = 2 + (len == 2 ? 0 : dp[i + 1, j - 1]);
                }
                else
                {
                    dp[i, j] = Math.Max(dp[i + 1, j], dp[i, j - 1]);
                }
            }
        }
        return dp[0, n - 1];
    }

    static void Main()
    {
        Console.WriteLine(LongestCommonSubsequence("ABC", "AC"));
        Console.WriteLine(LongestCommonSubsequence("ACE", "BD"));
        Console.WriteLine(LongestPalindromicSubsequence("ABCA"));
    }
}
```

**go**

```go
package main

import "fmt"

func longestCommonSubsequence(s1, s2 string) int {
	m := len(s1)
	n := len(s2)
	dp := make([][]int, m+1)
	for i := range dp {
		dp[i] = make([]int, n+1)
	}
	for i := 1; i <= m; i++ {
		for j := 1; j <= n; j++ {
			if s1[i-1] == s2[j-1] {
				dp[i][j] = dp[i-1][j-1] + 1
			} else {
				dp[i][j] = max(dp[i-1][j], dp[i][j-1])
			}
		}
	}
	return dp[m][n]
}

func longestPalindromicSubsequence(s string) int {
	n := len(s)
	if n == 0 {
		return 0
	}
	dp := make([][]int, n)
	for i := range dp {
		dp[i] = make([]int, n)
		dp[i][i] = 1
	}
	for length := 2; length <= n; length++ {
		for i := 0; i+length-1 < n; i++ {
			j := i + length - 1
			if s[i] == s[j] {
				inner := 0
				if length > 2 {
					inner = dp[i+1][j-1]
				}
				dp[i][j] = 2 + inner
			} else {
				dp[i][j] = max(dp[i+1][j], dp[i][j-1])
			}
		}
	}
	return dp[0][n-1]
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func main() {
	fmt.Println(longestCommonSubsequence("ABC", "AC"))
	fmt.Println(longestCommonSubsequence("ACE", "BD"))
	fmt.Println(longestPalindromicSubsequence("ABCA"))
}
```

- The LCS table has `m + 1` rows and `n + 1` columns. Row 0 and column 0 stay 0, which are the base cases.
- Both loops start at 1 and compare `s1[i − 1]` with `s2[j − 1]`. That is the last character of each prefix.
- On a match the cell takes the diagonal plus 1. On a mismatch it takes the bigger of top and left.
- In the LPS function every `dp[i][i]` is set to 1 first. The outer loop then goes over lengths 2 to n, and `j = i + len − 1` is the right end.
- When the ends match and the length is 2 there is nothing inside, so we add 0. Otherwise we add `dp[i + 1][j − 1]`.
- The LPS function returns 0 for an empty string, because `dp[0][n − 1]` would not exist.

## 9. Time and Space Complexity

Each cell is filled once with O(1) work. So the time is the number of cells.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive recursion (LCS) | O(2^(m + n)) | O(m + n) | every mismatch makes two calls, stack depth is m + n |
| LCS table | O(m × n) | O(m × n) | (m + 1) × (n + 1) cells, O(1) each |
| LCS with two rows | O(m × n) | O(n) | each row only reads the row above |
| LPS table | O(n²) | O(n²) | about n² / 2 cells with i ≤ j |

For LCS each cell only reads the current row and the row above. So you can keep just two rows and cut space to O(n). Do this only when you need the length and not the subsequence itself.

For LPS the table is n × n but only the upper half is used. That is still O(n²) space.

## 10. Common Mistakes

These are the bugs beginners hit most often in string DP.

- **Off by one in the characters.** Comparing `s1[i]` with `s2[j]` in an (m + 1) × (n + 1) table skips the first letter and reads past the end. Fix: cell `dp[i][j]` compares `s1[i − 1]` with `s2[j − 1]`.
- **Wrong base cases.** Setting the empty row and column to 0 for every problem. Fix: ask what the answer is against an empty string. For Edit Distance it is i or j.
- **Wrong fill order for one string.** Filling row by row from i = 0 reads `dp[i + 1][...]` before it is filled. Fix: fill by length, or run i from n − 1 down to 0.
- **Mixing up subsequence and substring.** For the longest common substring a mismatch must reset the cell to 0, and the answer is the biggest cell in the table. Fix: decide first whether the characters must be next to each other.
- **Reading the wrong answer cell.** The two string answer is `dp[m][n]` and the single string answer is `dp[0][n − 1]`. Fix: write down which cell means the whole input.
- **Recursion without storing answers.** Plain recursion repeats subproblems and becomes exponential. Fix: use the table or cache every (i, j) answer.

## 11. When To Use It

Look for these signals in the problem statement.

- You are given **two strings** and asked to compare, align or convert one into the other.
- It asks for the **longest** or **shortest** subsequence, or the **minimum number of operations** such as insert, delete or replace.
- It asks about **palindromes** or parts of a single string, where the answer for a part depends on smaller parts inside it.
- String lengths are up to a few thousand, so an O(n × m) or O(n²) table fits in time.

![Decision. If the answer is built by comparing characters, use dp over prefixes of size (m+1) × (n+1) when two strings are given, otherwise dp over substrings of size n × n](images/dp-string/12-when-to-use-c55711f9.png)

*First check that characters are compared, then count the strings.*

### Classic Problems

- Longest Common Subsequence, LeetCode 1143 (two strings, the example above)
- Edit Distance, LeetCode 72 (two strings)
- Shortest Common Supersequence, LeetCode 1092 (two strings)
- Longest Palindromic Subsequence, LeetCode 516 (one string, the example above)
- Distinct Subsequences, LeetCode 115 (two strings, counting)

## 12. Key Takeaways

- String DP stores the answer for every pair of prefixes or every substring in a table, so each subproblem is solved once.
- Two strings: `dp[i][j]` covers the first i characters of s1 and the first j of s2. The table is (m + 1) × (n + 1) and the answer is `dp[m][n]`.
- One string: `dp[i][j]` covers the substring from i to j. The table is n × n and the answer is `dp[0][n − 1]`.
- At every cell compare the last characters. A match uses the diagonal. A mismatch drops one character and reads top or left.
- Base cases sit on the empty row and column or on the single letters. Their values depend on the problem.
- Fill two string tables row by row and single string tables by increasing length.
- Time is O(m × n) or O(n²) instead of exponential recursion.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/longest-common-subsequence.md) |
| 2 | [Edit Distance](https://leetcode.com/problems/edit-distance/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/edit-distance.md) |
| 3 | [Decode Ways](https://leetcode.com/problems/decode-ways/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/decode-ways.md) |
| 4 | [Word Break](https://leetcode.com/problems/word-break/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/word-break.md) |
| 5 | [Wildcard Matching](https://leetcode.com/problems/wildcard-matching/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/wildcard-matching.md) |
