# Introduction to KMP (Knuth Morris Pratt)

*Strings › KMP (Knuth Morris Pratt)*

> Learn how KMP achieves guaranteed linear time string matching using a precomputed failure function that avoids re-examining text characters

Source: https://algorithmxlr8.io/dsa-topic/strings-kmp-knuth-morris-pratt

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/strings-kmp-knuth-morris-pratt-b2f5970f87de3a821ee8.mp4)

[![Video lesson](images/strings-kmp-knuth-morris-pratt/video-poster.webp)](https://media.algorithmxlr8.io/dsa/strings-kmp-knuth-morris-pratt-b2f5970f87de3a821ee8.mp4)

## Introduction

**KMP (Knuth Morris Pratt)** is a string matching algorithm. It finds every place where a short string called the **pattern** appears inside a longer string called the **text**. It runs in **O(n + m)** time, where n is the length of the text and m is the length of the pattern.

Think of searching a long row of beads for the order `R B R B R G`. Here R is red, B is blue and G is green. You match five beads and the sixth one is wrong. A careless searcher steps back and starts over from the second bead. A smart searcher sees that the last three beads `R B R` are already the start of the order, and simply carries on from there.

The simple way of matching can cost O(n × m) on unlucky inputs. KMP never does: its time is linear for every input. Its helper array is called the **LPS array**. The same array also solves many interview problems about prefixes, suffixes and repeating strings.

In this doc you will learn why naive matching is slow and the one idea behind KMP. Then you will see what the LPS array means and how to build it. After that comes a full dry run of the search, the code, and how to spot KMP in a question.

![Pattern ABABAC is turned into the LPS array 0, 0, 1, 2, 3, 0, which is used to scan the text ABABABCABABAC once and find a match at index 7](images/strings-kmp-knuth-morris-pratt/01-overview-6e622737.png)

*Build the LPS array from the pattern once, then scan the text once.*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. Given `text = "ABABABCABABAC"` (13 characters, indices 0 to 12) and `pattern = "ABABAC"` (6 characters), find every index where the pattern starts in the text.

The answer is **7**: `text[7..12]` is ABABAC. Here `text[7..12]` means the characters from index 7 to index 12, both included.

### The naive way

Try every start position s from 0 to n − m. At each one, compare the pattern with the text character by character and stop at the first mismatch.

| Start | What happens | Checks |
|---|---|---|
| 0 | ABABA matches, then text[5] B ≠ C | 6 |
| 1 | text[1] B ≠ A | 1 |
| 2 | ABAB matches, then text[6] C ≠ A | 5 |
| 3 | text[3] B ≠ A | 1 |
| 4 | AB matches, then text[6] C ≠ A | 3 |
| 5 | text[5] B ≠ A | 1 |
| 6 | text[6] C ≠ A | 1 |
| 7 | all 6 match, **match at 7** | 6 |

That is 6 + 1 + 5 + 1 + 3 + 1 + 1 + 6 = **24 comparisons** to find one match.

![Naive matching: start 0 costs 6 checks, starts 1 to 6 cost 12 checks, start 7 matches with 6 checks, 24 in total](images/strings-kmp-knuth-morris-pratt/02-naive-df30c947.png)

*The naive way starts again at every position: 24 checks in total.*

### Why the naive way is slow

There are n − m + 1 start positions and each can cost up to m comparisons. That is **O(n × m)** in the worst case.

For example, a text of 1,000,000 letters A and a pattern of 999 letters A followed by one B. Almost every start matches 999 letters and then fails on the B, which is about a billion comparisons.

The real waste is that naive matching forgets what it learned. At start 0 it already read text[0] to text[4], yet start 1 and start 2 read text[2], text[3] and text[4] again. The text pointer keeps moving backward.

## 2. The Core Idea

Look at start 0 again. The first five characters matched, so we know for sure that `text[0..4]` is ABABA. Then `text[5]` is B and the pattern wants C, a mismatch.

ABABA ends with ABA, and the pattern also begins with ABA. So `text[2..4]` already matches `pattern[0..2]`. We do not need to read those characters again.

A piece like ABA that is both the start and the end of a string is called a **border**. Section 3 defines it exactly.

![Text cells 0 to 5: cells 0 and 1 are no longer needed, cells 2 to 4 form ABA which is kept, cell 5 is the mismatch](images/strings-kmp-knuth-morris-pratt/03-mismatch-32907be7.png)

*The last 3 matched letters ABA already match the start of the pattern.*

So KMP keeps the text pointer at index 5 and continues by comparing `text[5]` with `pattern[3]`, as if the pattern had slid right by 2 places.

![Matched part ABABA, its longest border ABA of length 3, so resume with j = 3 while i stays 5](images/strings-kmp-knuth-morris-pratt/04-core-idea-01c3b70a.png)

*The length of the overlap tells us where to resume in the pattern.*

> 💡 **On a mismatch, never move back in the text.** Move the pattern pointer back to the length of the longest part of what matched that is both its start and its end.

Why is no match skipped? A new start s inside the matched part can only work if `text[s..4]` equals the start of the pattern. That piece is both an ending of ABABA and a beginning of ABABA.

Start 1 would need BABA to be a beginning of ABABA, and it is not. Start 2 needs ABA, and it is. The longest such overlap is the nearest start we have not ruled out, so jumping there is always safe.

This overlap depends only on the pattern, never on the text. So KMP computes it once for every prefix of the pattern, before the search, and stores it in the LPS array.

## 3. The LPS Array

A **prefix** of a string is a piece taken from its start, and a **suffix** is a piece taken from its end. **Proper** means the piece is not the whole string.

A proper prefix that is also a suffix is exactly the **border** from the core idea. LPS stands for **Longest proper Prefix which is also a Suffix**, so `lps[i]` is the length of the longest border of `pattern[0..i]`.

Take `pattern[0..4]` = ABABA. Its proper prefixes are A, AB, ABA and ABAB. Its proper suffixes are A, BA, ABA and BABA. A and ABA are in both lists. The longest is ABA, so `lps[4] = 3`.

![ABABA starts with ABA and ends with ABA, so lps4 = 3](images/strings-kmp-knuth-morris-pratt/05-border-f7cbcf03.png)

*ABABA starts and ends with the same 3 letters, so lps[4] = 3.*

Doing the same for every index of ABABAC gives the full array.

| i | pattern[0..i] | Longest border | lps[i] |
|---|---|---|---|
| 0 | A | none | 0 |
| 1 | AB | none | 0 |
| 2 | ABA | A | 1 |
| 3 | ABAB | AB | 2 |
| 4 | ABABA | ABA | 3 |
| 5 | ABABAC | none | 0 |

![Pattern ABABAC with lps values 0, 0, 1, 2, 3, 0 under each letter](images/strings-kmp-knuth-morris-pratt/06-lps-table-38f41d5c.png)

*lps grows while the pattern repeats ABAB and drops to 0 at C.*

`lps[5]` is 0 because every suffix of ABABAC ends with C. But C appears only at the very end, so no proper prefix ends with C.

Two more examples. AAAA gives `[0, 1, 2, 3]`, because every shorter run of A is a border. ABCDE gives `[0, 0, 0, 0, 0]`, because nothing repeats. Then every mismatch sends the pattern pointer back to 0, and KMP is still O(n + m) because the text pointer never moves back.

> **Note:** During the search we read `lps[j − 1]`, not `lps[j]`. When j characters have matched, the matched part is `pattern[0..j − 1]`, and its border length is stored at index j − 1.

## 4. Building the LPS Array

Checking every prefix against every suffix for each index would take O(m²) or more. KMP builds the array in O(m) with the same trick it uses in the search: it compares the pattern against itself.

It keeps two variables. `i` is the index being filled, starting at 1. `len` is the length of the current border of `pattern[0..i − 1]`, starting at 0. `lps[0]` is always 0, because a single character has no proper prefix.

- **Match**, `pattern[i] == pattern[len]`: the border grows by one. Set `len++`, `lps[i] = len`, then `i++`.
- **Mismatch with `len > 0`**: try the next shorter border with `len = lps[len − 1]`. `i` stays, so the same character is compared again.
- **Mismatch with `len == 0`**: there is no border. Set `lps[i] = 0`, then `i++`.

Why `len = lps[len − 1]`? The current border is `pattern[0..len − 1]`. Any shorter border of the whole prefix must also be a border of this piece. The longest such border is `lps[len − 1]`, which we already computed. So we jump straight to it instead of testing every shorter length.

### Dry run on ABABAC

| Step | i | len | Compare | Result |
|---|---|---|---|---|
| 1 | 1 | 0 | B vs pattern[0] A | mismatch, len = 0, so lps[1] = 0 |
| 2 | 2 | 0 | A vs pattern[0] A | match, len = 1, lps[2] = 1 |
| 3 | 3 | 1 | B vs pattern[1] B | match, len = 2, lps[3] = 2 |
| 4 | 4 | 2 | A vs pattern[2] A | match, len = 3, lps[4] = 3 |
| 5 | 5 | 3 | C vs pattern[3] B | mismatch, len = lps[2] = 1 |
| 6 | 5 | 1 | C vs pattern[1] B | mismatch, len = lps[0] = 0 |
| 7 | 5 | 0 | C vs pattern[0] A | mismatch, len = 0, so lps[5] = 0 |

The result is `lps = [0, 0, 1, 2, 3, 0]` after 7 comparisons.

### The double fallback at i = 5

At index 5 one mismatch causes two fallbacks in a row. The border ABA fails, so it tries the shorter border A. That also fails, so len reaches 0. Only then is `lps[5]` set and `i` moves on.

![At index 5 C fails against pattern3 and len falls to lps2 = 1. C fails against pattern1 and len falls to lps0 = 0. C fails against pattern0, so lps5 = 0](images/strings-kmp-knuth-morris-pratt/07-build-fallback-1c4802ad.png)

*At i = 5, len falls 3 → 1 → 0 before lps[5] is set to 0.*

> 💡 **On a mismatch, never reset len straight to 0.** Fall back with `len = lps[len − 1]` until the characters match or len is 0.

## 5. The KMP Search

The search uses two pointers. `i` is the index in the text and never moves back. `j` is the index in the pattern, which is also the number of pattern characters matched so far. Both start at 0, and m is the pattern length.

- **Match**, `text[i] == pattern[j]`: move both, `i++` and `j++`.
- **Full match**, `j == m`: the pattern starts at `i − m`. Record it, then set `j = lps[j − 1]` to keep searching.
- **Mismatch with `j > 0`**: set `j = lps[j − 1]` and compare the same `text[i]` again.
- **Mismatch with `j == 0`**: nothing to fall back to, so `i++`.

![Decision chart: if texti equals patternj move both and check j == m to record a match; otherwise if j > 0 set j = lpsj − 1, else move i](images/strings-kmp-knuth-morris-pratt/08-search-rules-23e76863.png)

*Each step either moves i forward or moves j back.*

### Why the fallback is safe

When j characters have matched, `text[i − j..i − 1]` equals `pattern[0..j − 1]`. Its longest border has length `lps[j − 1]`, so the last `lps[j − 1]` text characters already match the start of the pattern. Setting j to that value keeps them and skips only starts that cannot match.

### Overlapping matches

After a full match KMP sets `j = lps[m − 1]` instead of 0. Searching AA in AAAA then finds 0, 1 and 2. Resetting j to 0 would find only 0 and 2.

> **Note:** Building the LPS array and the search use the same fallback rule. The search is the build loop with a second string, the text, in place of the pattern's own characters.

## 6. Step by Step Example

Let us run the search on `text = "ABABABCABABAC"` and `pattern = "ABABAC"` with `lps = [0, 0, 1, 2, 3, 0]`. Both pointers start at 0.

### Match ABABA

`text[0..4]` is ABABA and matches `pattern[0..4]`. After 5 matches, `i = 5` and `j = 5`.

### The first mismatch

`text[5]` is B and `pattern[5]` is C. Since j > 0, set `j = lps[4] = 3`. `i` stays 5.

![Text cells 0 to 4 matched. Cell 5 B is a mismatch against pattern5 C, so j = lps4 = 3](images/strings-kmp-knuth-morris-pratt/09-search-first-mismatch-5d4e75c1.png)

*B ≠ C at i = 5, so j falls from 5 to 3.*

### Fall back and match

Now compare `text[5]` B with `pattern[3]` B. They match, so `i = 6` and `j = 4`. The fallback paid off at once: ABA was kept and the next character matched.

![Cells 0 and 1 are behind and cells 2 to 4 are the trusted ABA. Cell 5 B matches pattern3 B, so now i = 6 and j = 4](images/strings-kmp-knuth-morris-pratt/10-search-fallback-match-0180df5c.png)

*The kept ABA plus B gives ABAB matched, j = 4.*

### C fails three times

`text[6]` is C and `pattern[4]` is A. That is a mismatch, so `j = lps[3] = 2`. C against `pattern[2]` A fails again, so `j = lps[1] = 0`. C against `pattern[0]` A fails with j = 0, so `i = 7`.

![Cells 2 to 5 matched ABAB, cell 6 C fails against A three times, j goes 4, 2, 0 and then i moves to 7](images/strings-kmp-knuth-morris-pratt/11-search-double-fallback-8ae50293.png)

*C matches no part of the pattern, so j falls to 0 and i moves to 7.*

### The full match

`text[7..12]` is ABABAC, and all 6 characters match. Now `i = 13` and `j = 6 = m`, so record the start `13 − 6 = 7` and set `j = lps[5] = 0`. Since `i = 13` is the end of the text, the loop stops.

![Text cells 7 to 12 ABABAC all match, i = 13, start = 13 − 6 = 7, then j = lps5 = 0](images/strings-kmp-knuth-morris-pratt/12-search-match-e1e56e52.png)

*All 6 characters match, so the pattern starts at index 7.*

| Comparisons | i | j | text vs pattern | Result |
|---|---|---|---|---|
| 1 to 5 | 0 to 4 | 0 to 4 | ABABA vs ABABA | 5 matches, i = 5, j = 5 |
| 6 | 5 | 5 | B vs C | mismatch, j = lps[4] = 3 |
| 7 | 5 | 3 | B vs B | match, i = 6, j = 4 |
| 8 | 6 | 4 | C vs A | mismatch, j = lps[3] = 2 |
| 9 | 6 | 2 | C vs A | mismatch, j = lps[1] = 0 |
| 10 | 6 | 0 | C vs A | mismatch with j = 0, i = 7 |
| 11 to 16 | 7 to 12 | 0 to 5 | ABABAC vs ABABAC | 6 matches, j = 6, record 7 |

The answer is **[7]**. KMP used 16 comparisons where the naive way used 24, and `i` went from 0 to 13 without ever moving back.

## 7. Code Implementation

`computeLPS` returns the LPS array of the pattern. `kmpSearch` returns the start index of every match of the pattern in the text, in order, and an empty list when the pattern is empty or longer than the text.

C# uses PascalCase names. Python uses snake_case names. Python and Go call `len` `length` instead, because `len` is a built in function in both languages. The main part of each program runs the dry run example and prints the results.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

vector<int> computeLPS(const string& pattern) {
    int m = pattern.size();
    vector<int> lps(m, 0);
    int len = 0;
    int i = 1;
    while (i < m) {
        if (pattern[i] == pattern[len]) {
            len++;
            lps[i] = len;
            i++;
        } else if (len != 0) {
            len = lps[len - 1];
        } else {
            lps[i] = 0;
            i++;
        }
    }
    return lps;
}

vector<int> kmpSearch(const string& text, const string& pattern) {
    int n = text.size();
    int m = pattern.size();
    vector<int> matches;
    if (m == 0 || m > n) {
        return matches;
    }
    vector<int> lps = computeLPS(pattern);
    int i = 0;
    int j = 0;
    while (i < n) {
        if (text[i] == pattern[j]) {
            i++;
            j++;
            if (j == m) {
                matches.push_back(i - j);
                j = lps[j - 1];
            }
        } else if (j != 0) {
            j = lps[j - 1];
        } else {
            i++;
        }
    }
    return matches;
}

int main() {
    string text = "ABABABCABABAC";
    string pattern = "ABABAC";
    vector<int> lps = computeLPS(pattern);
    cout << "lps =";
    for (int x : lps) {
        cout << " " << x;
    }
    cout << "\n";
    vector<int> matches = kmpSearch(text, pattern);
    cout << "matches =";
    for (int idx : matches) {
        cout << " " << idx;
    }
    cout << "\n";
    vector<int> overlap = kmpSearch("AAAA", "AA");
    cout << "overlap =";
    for (int idx : overlap) {
        cout << " " << idx;
    }
    cout << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] computeLPS(String pattern) {
        int m = pattern.length();
        int[] lps = new int[m];
        int len = 0;
        int i = 1;
        while (i < m) {
            if (pattern.charAt(i) == pattern.charAt(len)) {
                len++;
                lps[i] = len;
                i++;
            } else if (len != 0) {
                len = lps[len - 1];
            } else {
                lps[i] = 0;
                i++;
            }
        }
        return lps;
    }

    static List<Integer> kmpSearch(String text, String pattern) {
        int n = text.length();
        int m = pattern.length();
        List<Integer> matches = new ArrayList<>();
        if (m == 0 || m > n) {
            return matches;
        }
        int[] lps = computeLPS(pattern);
        int i = 0;
        int j = 0;
        while (i < n) {
            if (text.charAt(i) == pattern.charAt(j)) {
                i++;
                j++;
                if (j == m) {
                    matches.add(i - j);
                    j = lps[j - 1];
                }
            } else if (j != 0) {
                j = lps[j - 1];
            } else {
                i++;
            }
        }
        return matches;
    }

    public static void main(String[] args) {
        String text = "ABABABCABABAC";
        String pattern = "ABABAC";
        int[] lps = computeLPS(pattern);
        System.out.print("lps =");
        for (int x : lps) {
            System.out.print(" " + x);
        }
        System.out.println();
        List<Integer> matches = kmpSearch(text, pattern);
        System.out.print("matches =");
        for (int idx : matches) {
            System.out.print(" " + idx);
        }
        System.out.println();
        List<Integer> overlap = kmpSearch("AAAA", "AA");
        System.out.print("overlap =");
        for (int idx : overlap) {
            System.out.print(" " + idx);
        }
        System.out.println();
    }
}
```

**python**

```python
def compute_lps(pattern):
    m = len(pattern)
    lps = [0] * m
    length = 0
    i = 1
    while i < m:
        if pattern[i] == pattern[length]:
            length += 1
            lps[i] = length
            i += 1
        elif length != 0:
            length = lps[length - 1]
        else:
            lps[i] = 0
            i += 1
    return lps


def kmp_search(text, pattern):
    n = len(text)
    m = len(pattern)
    matches = []
    if m == 0 or m > n:
        return matches
    lps = compute_lps(pattern)
    i = 0
    j = 0
    while i < n:
        if text[i] == pattern[j]:
            i += 1
            j += 1
            if j == m:
                matches.append(i - j)
                j = lps[j - 1]
        elif j != 0:
            j = lps[j - 1]
        else:
            i += 1
    return matches


if __name__ == "__main__":
    text = "ABABABCABABAC"
    pattern = "ABABAC"
    print("lps =", *compute_lps(pattern))
    print("matches =", *kmp_search(text, pattern))
    print("overlap =", *kmp_search("AAAA", "AA"))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[] ComputeLPS(string pattern)
    {
        int m = pattern.Length;
        int[] lps = new int[m];
        int len = 0;
        int i = 1;
        while (i < m)
        {
            if (pattern[i] == pattern[len])
            {
                len++;
                lps[i] = len;
                i++;
            }
            else if (len != 0)
            {
                len = lps[len - 1];
            }
            else
            {
                lps[i] = 0;
                i++;
            }
        }
        return lps;
    }

    static List<int> KmpSearch(string text, string pattern)
    {
        int n = text.Length;
        int m = pattern.Length;
        List<int> matches = new List<int>();
        if (m == 0 || m > n)
        {
            return matches;
        }
        int[] lps = ComputeLPS(pattern);
        int i = 0;
        int j = 0;
        while (i < n)
        {
            if (text[i] == pattern[j])
            {
                i++;
                j++;
                if (j == m)
                {
                    matches.Add(i - j);
                    j = lps[j - 1];
                }
            }
            else if (j != 0)
            {
                j = lps[j - 1];
            }
            else
            {
                i++;
            }
        }
        return matches;
    }

    static void Main()
    {
        string text = "ABABABCABABAC";
        string pattern = "ABABAC";
        int[] lps = ComputeLPS(pattern);
        Console.WriteLine("lps = " + string.Join(" ", lps));
        List<int> matches = KmpSearch(text, pattern);
        Console.WriteLine("matches = " + string.Join(" ", matches));
        List<int> overlap = KmpSearch("AAAA", "AA");
        Console.WriteLine("overlap = " + string.Join(" ", overlap));
    }
}
```

**go**

```go
package main

import "fmt"

func computeLPS(pattern string) []int {
	m := len(pattern)
	lps := make([]int, m)
	length := 0
	i := 1
	for i < m {
		if pattern[i] == pattern[length] {
			length++
			lps[i] = length
			i++
		} else if length != 0 {
			length = lps[length-1]
		} else {
			lps[i] = 0
			i++
		}
	}
	return lps
}

func kmpSearch(text string, pattern string) []int {
	n := len(text)
	m := len(pattern)
	matches := []int{}
	if m == 0 || m > n {
		return matches
	}
	lps := computeLPS(pattern)
	i := 0
	j := 0
	for i < n {
		if text[i] == pattern[j] {
			i++
			j++
			if j == m {
				matches = append(matches, i-j)
				j = lps[j-1]
			}
		} else if j != 0 {
			j = lps[j-1]
		} else {
			i++
		}
	}
	return matches
}

func printList(label string, values []int) {
	fmt.Print(label, " =")
	for _, x := range values {
		fmt.Print(" ", x)
	}
	fmt.Println()
}

func main() {
	text := "ABABABCABABAC"
	pattern := "ABABAC"
	printList("lps", computeLPS(pattern))
	printList("matches", kmpSearch(text, pattern))
	printList("overlap", kmpSearch("AAAA", "AA"))
}
```

- In `computeLPS`, `lps[0]` stays 0, `i` starts at 1 and `len` at 0.
- `len = lps[len − 1]` is the fallback. That branch does not change `i`, so the same character is compared with a shorter border.
- In `kmpSearch`, the guard `m == 0 || m > n` returns an empty list before `pattern[0]` or `lps[j − 1]` could be read out of range.
- `i` grows only on a match or on a mismatch with `j == 0`. It is never decreased.
- When `j == m`, `i` has already moved past the last matched character, so the match starts at `i − j`. Then `j = lps[j − 1]` allows overlapping matches.
- The program prints `lps = 0 0 1 2 3 0`, `matches = 7` and `overlap = 0 1 2`, the same as the dry runs.

## 8. Time and Space Complexity

Both loops are linear because one pointer only moves forward and the other can only fall back as far as it has risen.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive matching | O(n × m) | O(1) | n − m + 1 starts, up to m checks each |
| Build LPS array | O(m) | O(m) | At most 2m comparisons |
| KMP search | O(n) | O(1) extra | At most 2n comparisons |
| KMP total | O(n + m) | O(m) | Build once, then scan the text once |

In the search, every loop step makes one comparison. A match raises j by 1 and moves i. A fallback lowers j by at least 1, and j never goes below 0, so there are never more fallbacks than matches.

Matches and the `j == 0` mismatches each move i, so there are at most n of them together. Fallbacks add at most n more, so the search makes at most 2n comparisons. The same argument with `len` gives at most 2m for building. In our example: 16 comparisons for n = 13 and 7 for m = 6.

The bound is for the whole run, not for each character. A single text character can be compared several times: C at index 6 was compared 3 times. It is paid for by the matches before it.

Space is O(m) for the LPS array. The output list holds one index per match, which is extra only if you keep all of them.

> 💡 **The text pointer never moves back.** So KMP's O(n + m) holds for every input, with no bad case.

## 9. Common Mistakes

These are the bugs beginners hit most often with KMP.

- **Resetting len to 0 on a mismatch.** It gives a wrong LPS array: for AABAAA the correct array is [0, 1, 0, 1, 2, 2], but resetting gives 1 for the last index. Fix: fall back with `len = lps[len − 1]`.
- **Moving i on a fallback.** After `len = lps[len − 1]` or `j = lps[j − 1]` the same character must be compared again. Fix: increase i only on a match or when the pointer is already 0.
- **Reading lps[j] instead of lps[j − 1].** j counts matched characters, so the last matched one is `pattern[j − 1]`. Fix: always fall back with `lps[j − 1]`.
- **Setting j to 0 after a full match.** It misses overlapping matches: AA in AAAA gives 0 and 2 instead of 0, 1 and 2. Fix: set `j = lps[m − 1]`.
- **Reporting the wrong start index.** After the last matching character i has already moved one step further. So the start is `i − m`, not `i − m + 1`. Fix: test on the example, which must return 7.
- **Forgetting edge cases.** An empty pattern or a pattern longer than the text makes the code read outside the arrays. Fix: return an empty list first when `m == 0` or `m > n`.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks whether, where or how many times a fixed pattern appears in a text.
- It needs guaranteed linear time, for example inputs with long runs of the same letter.
- It talks about a prefix that is also a suffix, a string built by repeating a smaller piece, or the shortest repeating unit.
- It can be turned into a search, for example checking if one string is a rotation of another by searching for it in `s + s`.

![Decision chart: if you need to find a fixed pattern in a text use KMP search, else if the question asks for a prefix that is also a suffix use the LPS array alone, otherwise try another pattern](images/strings-kmp-knuth-morris-pratt/13-when-to-use-654f9105.png)

*First ask if it is a search, then if it is about borders.*

### KMP vs Rabin Karp

| Aspect | KMP | Rabin Karp |
|---|---|---|
| Worst case | O(n + m) | O(n × m) with many hash collisions |
| Average case | O(n + m) | O(n + m) |
| Core idea | LPS array of the pattern | Rolling hash of each window |
| Best fit | One pattern, hard time limit | Many patterns of the same length, duplicate substrings |

### Classic problems

- Find the Index of the First Occurrence in a String, LeetCode 28 (plain KMP search)
- Repeated Substring Pattern, LeetCode 459 (with `L = lps[n − 1]`, the answer is true when L > 0 and `n % (n − L) == 0`)
- Shortest Palindrome, LeetCode 214 (the last LPS value of `s + "#" + reverse(s)` is the length of the longest palindrome at the start of s)
- Longest Happy Prefix, LeetCode 1392 (the answer is the first `lps[n − 1]` characters of s)
- Rotate String, LeetCode 796 (search for goal inside `s + s`)

## 11. Key Takeaways

- KMP finds every occurrence of a pattern in a text in O(n + m) time, for every input.
- `lps[i]` is the length of the longest proper prefix of `pattern[0..i]` that is also its suffix. It depends only on the pattern.
- On a mismatch after j matches, set `j = lps[j − 1]` and compare the same text character again. The text pointer never moves back.
- The LPS array is built with the same fallback, `len = lps[len − 1]`, in O(m) time and O(m) space.
- After a full match, set `j = lps[m − 1]` so overlapping matches are found.
- The LPS array alone solves prefix and suffix problems such as Longest Happy Prefix, Repeated Substring Pattern and Shortest Palindrome.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Find the Index of the First Occurrence in a String](https://leetcode.com/problems/find-the-index-of-the-first-occurrence-in-a-string/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/find-the-index-of-the-first-occurrence-in-a-string.md) |
| 2 | [Shortest Palindrome](https://leetcode.com/problems/shortest-palindrome/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/shortest-palindrome.md) |
| 3 | [Repeated Substring Pattern](https://leetcode.com/problems/repeated-substring-pattern/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/repeated-substring-pattern.md) |
| 4 | [Longest Happy Prefix](https://leetcode.com/problems/longest-happy-prefix/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/longest-happy-prefix.md) |
