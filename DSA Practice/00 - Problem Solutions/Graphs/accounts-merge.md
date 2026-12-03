# Accounts Merge

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: graph, union find · Category: Graphs

> Brute force to optimized: repeated pairwise account merging scans versus Union-Find over emails.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/accounts-merge  
Code editor: https://algorithmxlr8.io/solve-dsa/accounts-merge

## 1. Problem Statement

**Problem Summary:** Given a list of accounts, each formatted as [name, email1, email2, ...], where the same person may have multiple accounts listed (identifiable by sharing at least one common email), merge accounts belonging to the same person, returning one account per actual person with all their emails combined and sorted.

![](../images/accounts-merge/1785435225400-663438907.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | accounts list, each [name, emails...] |
| Output | Merged accounts, one per actual person, emails sorted |
| Key Insight | Union-Find naturally groups emails that end up connected (directly or indirectly) through shared appearances across accounts |
| Constraints | Up to 1000 accounts |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Merge groups that share ANY common element, possibly transitively" | Union-Find (Disjoint Set Union): union all emails within the same account together, letting shared emails across DIFFERENT accounts transitively merge entire groups |

---

## 3. Understand the Problem

Within a single account listing, all its emails clearly belong to the same person, so UNION them together. If two DIFFERENT account listings share even one common email, Union-Find automatically and transitively merges their entire email groups together (since union operations chain naturally), correctly identifying that they belong to the SAME actual person, even across many accounts.

> **Analogy: Merging Duplicate Contact Entries That Share Any Phone Number or Email**
> 
> Picture merging duplicate contact entries in a phonebook where multiple entries might actually be the SAME person, identifiable by sharing at least one phone number or email in common, even if the connection is INDIRECT (entry A shares an email with B, and B shares a different email with C, so A, B, and C are all actually the same person).

![](../images/accounts-merge/1785435227734-312031600.png)

*Union emails within the same account; two accounts sharing any email end up in the same group*

---

## 4. Understand with Examples

### Example accounts (see input)

Result: [["John","john00@mail.com","john_newyork@mail.com","johnsmith@mail.com"],["Mary","mary@mail.com"],["John","johnnybravo@mail.com"]]. The first two "John" accounts share "johnsmith@mail.com" and merge together; "Mary" and the other "John" (with a different email) stay separate.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every email seen across all accounts becomes a node in a Union-Find structure.  
>   
> Observation 2: Within a single account, union its FIRST email with every other email in that same account, directly connecting all emails belonging to that one listing.  
>   
> Observation 3: Since accounts are processed one at a time, if a later account's email was ALSO seen in an earlier account, the union operations naturally chain together, transitively merging the two accounts' entire email groups, even without ever comparing two accounts against each other directly.  
>   
> Observation 4: After processing every account, group all emails by their Union-Find ROOT; each group represents one actual person's complete, merged set of emails, which gets sorted and prefixed with that person's name (found via any email in the group) to form the final answer.

This leads to Union-Find over emails, grouping by final root after processing all accounts, then sorting each group.

---

## 6. Brute Force Solution

Repeatedly scan the entire accounts list, merging any two accounts that share a common email, looping until a full pass produces no further merges.

**python**

```python
def accounts_merge_brute(accounts):
    groups = [set(acc[1:]) for acc in accounts]
    names = [acc[0] for acc in accounts]
    changed = True
    while changed:
        changed = False
        for i in range(len(groups)):
            for j in range(i + 1, len(groups)):
                if groups[i] and groups[j] and groups[i] & groups[j]:      # share ANY email
                    groups[i] |= groups[j]
                    groups[j] = set()                                        # merged away
                    changed = True
    return [[names[i]] + sorted(groups[i]) for i in range(len(groups)) if groups[i]]
```

**java**

```java
// Conceptually: repeatedly scan every PAIR of accounts, merging any two
// that share a common email, looping until a full pass over all pairs
// produces no further merges. Correct, but this costs O(accounts^2)
// pairwise comparisons per pass, potentially repeated many times.
```

### Why the code is written this way

- Directly comparing every pair of accounts for shared emails implements the merging definition literally.
- This costs O(accounts squared) pairwise comparisons per pass, potentially repeated many times; Union-Find processes each account just once, letting shared emails naturally chain merges together.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(accounts squared times emails per account) or worse, due to repeated pairwise comparisons.  
> **Space:** O(total emails) for the groups.

**Limitation:** Union-Find processes each account exactly once, letting the union operations themselves naturally chain together any transitively connected accounts.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Initialize a Union-Find structure where every DISTINCT email seen becomes its own node, and a map from each email to the account holder's name. For each account, union its first email with every other email in that SAME account. After processing all accounts, group every email by its FINAL root (via find). For each group, sort its emails, and prepend the account holder's name (looked up via any email in the group, since they all share the same person's name) to form one merged account entry.

Use Union-Find over emails, unioning within each account, then group by final root and sort.

---

## 9. Optimized Solution

### Dry run for the two "John" accounts sharing "johnsmith@mail.com"

| Step | Action |
|---|---|
| Account 1: John, johnsmith, john_newyork | union(johnsmith, john_newyork) |
| Account 2: John, johnsmith, john00 | union(johnsmith, john00) |
| Result | johnsmith, john_newyork, and john00 all end up in the SAME group, transitively |

**python**

```python
def accounts_merge(accounts):
    parent = {}
    email_to_name = {}
    def find(x):
        if parent[x] != x:
            parent[x] = find(parent[x])
        return parent[x]
    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb
    for acc in accounts:
        name = acc[0]
        for email in acc[1:]:
            if email not in parent:
                parent[email] = email
            email_to_name[email] = name
            if email != acc[1]:
                union(acc[1], email)                              # union within the SAME account
    groups = {}
    for email in parent:
        root = find(email)
        groups.setdefault(root, []).append(email)
    return [[email_to_name[root]] + sorted(emails) for root, emails in groups.items()]
```

**java**

```java
// Conceptually identical to Python: a Union-Find map keyed by email
// string, plus an email-to-name map. Union every email in an account
// with that account's first email, then group all emails by their final
// root, sorting each group and prepending the associated name.
```

### Why This Works

Unioning every email within a single account together correctly establishes that they all belong to the same person; because accounts are processed in sequence and any email SHARED between two different accounts triggers a union connecting their respective groups, the Union-Find structure naturally and transitively merges ALL accounts belonging to the same actual person, even across chains of shared emails spanning many accounts, without ever needing explicit pairwise account comparisons.

> **Time and Space Complexity**
> 
> **Time:** O(total emails times inverse Ackermann function, plus total emails log(total emails) for sorting each group).  
> **Space:** O(total emails) for the Union-Find structure.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Repeated pairwise account merging scans | O(accounts^2 times emails) or worse | O(total emails) | Correct, but far slower. |
| Union-Find over emails | O(total emails times inverse Ackermann, plus sorting) | O(total emails) | The expected, efficient solution. |

---

## 11. Key Takeaways

Accounts Merge is a hallmark Union-Find application: merging groups by shared elements (emails), even transitively across many accounts.

### Common Mistakes

- Comparing accounts pairwise directly instead of using Union-Find, missing the natural transitive-merging benefit Union-Find provides for free.
- Forgetting to sort each group's emails before constructing the final merged account entry.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Two people happen to share the same NAME but no emails | They remain SEPARATE merged accounts, since merging is based on shared emails, not names. |
| An account with only one email, shared by no one else | Remains its own separate merged account. |

### Interview Tips

Explicitly stating "union emails within an account; shared emails across accounts transitively chain the unions together" demonstrates the key Union-Find insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"merge groups sharing common elements, possibly transitively across many groups"**, think: Union-Find (Disjoint Set Union).

### Interview Follow-up Questions

- How would you handle this if accounts also needed to be merged by PHONE NUMBER in addition to email, requiring nodes of two different types?

### Pattern Connections

- Number of Provinces and Find if Path Exists in Graph, other classic Union-Find applications.

> **Complexity Summary**
> 
> The repeated pairwise merging brute force costs O(accounts squared times emails) or worse; the Union-Find approach costs effectively linear time plus sorting, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** Union-Find (Disjoint Set Union) over shared elements (emails).
- **Core Idea:** union all emails within each account; shared emails across accounts transitively chain the merges together.
- **Time:** O(accounts squared times emails) or worse for the brute force, effectively linear plus sorting for Union-Find.
- **Space:** O(total emails) for both.
- **Most Important Observation:** Union-Find naturally handles TRANSITIVE merging across many accounts without explicit pairwise comparisons.
- **Interview Difficulty:** a very frequently asked, classic medium-level Union-Find problem.
- **One line memory trick:** union emails within an account, group by final root.

---

# Practice in the code editor

## Problem

Given a list of accounts where each element accounts[i] is a list of strings, where the first element accounts[i][0] is a name, and the rest of the elements are emails representing emails of the account.

Now, we would like to merge these accounts. Two accounts definitely belong to the same person if there is some common email to both accounts. Note that even if two accounts have the same name, they may belong to different people as people could have the same name. A person can have any number of accounts initially, but all of their accounts definitely have the same name.

Merging is transitive: if account A shares an email with account B, and B shares an email with account C, then A, B and C all belong to the same person and become one account, even if A and C have no email in common.

After merging the accounts, return the accounts in the following format: the first element of each account is the name, and the rest of the elements are emails in sorted order. Each email appears only once in a merged account.

On LeetCode the merged accounts may be returned in any order. This judge expects one fixed order: merged accounts are printed in increasing order of the smallest input index among the accounts they contain (so the merged account that contains accounts[0] comes first). Emails inside an account are sorted in plain character (ASCII) order, so for example "john00@mail.com" comes before "john_newyork@mail.com", which comes before "johnsmith@mail.com".

Input format: the first line contains an integer n, the number of accounts. Each of the next n lines describes one account as name k email1 email2 ... emailk, where k is the number of emails of that account, all separated by single spaces.

Output format: print one line per merged account: the name followed by its sorted emails, separated by single spaces.

## Examples

**Example 1**

```
Input:  accounts = [["John","johnsmith@mail.com","john_newyork@mail.com"],["John","johnsmith@mail.com","john00@mail.com"],["Mary","mary@mail.com"],["John","johnnybravo@mail.com"]]
Output: [["John","john00@mail.com","john_newyork@mail.com","johnsmith@mail.com"],["Mary","mary@mail.com"],["John","johnnybravo@mail.com"]]
```

The first and second John accounts are the same person because they share the email johnsmith@mail.com, so they merge into one account with three sorted emails. The Mary account and the last John account share no email with any other account, so they stay separate; the last John is a different person who happens to have the same name. The merged John account contains account 0, so it is printed first, then Mary (account 2), then the other John (account 3).

## Constraints

- `1 <= accounts.length <= 1000`
- `2 <= accounts[i].length <= 10`
- `1 <= accounts[i][j].length <= 30`
- `accounts[i][0] consists of English letters`
- `accounts[i][j] (for j > 0) is a valid email`

## Hints

<details><summary>Hint 1</summary>

Union all emails within the same account together.

</details>

<details><summary>Hint 2</summary>

Shared emails across different accounts transitively chain unions.

</details>

<details><summary>Hint 3</summary>

Group all emails by their final root, sort each group, and prepend the name.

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
4
John 2 johnsmith@mail.com john_newyork@mail.com
John 2 johnsmith@mail.com john00@mail.com
Mary 1 mary@mail.com
John 1 johnnybravo@mail.com
```

Expected output:

```
John john00@mail.com john_newyork@mail.com johnsmith@mail.com
Mary mary@mail.com
John johnnybravo@mail.com
```

