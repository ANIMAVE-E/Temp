# sort

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-sort

sort genuinely actually orders a real set of lines defaulting to an alphabetic order switching to numeric with the -n flag and pairing naturally with uniq.

This topic covers sort specifically continuing the files and text processing module following cut covered in the previous part of this same module.

It directly reuses comparison operators covered in dedicated depth in an earlier module since sort genuinely performs a real similar line by line comparison.

The next topic uniq covers a genuinely closely related real tool commonly actually paired directly with sort in practice.

---

## 1. What is It?

sort genuinely actually orders a real set of lines defaulting to alphabetic switching to numeric with -n.

- Genuinely actually orders a real given set of lines alphabetically by real actual default behavior
- Switches to a genuine real numeric order using the -n flag essential for a real actual correct number comparison

![sort genuinely actually orders a real given set of lines alphabetically unless told otherwise](../images/scripting-sort/1785687403472-185920250.png)

*The core defining purpose this entire topic is actually built around*

---

## 2. Why Do We Need It?

A genuine real script often needs to actually present or process a list of value in a meaningful real defined order.

- Enables a genuine real script to actually present or process data in a meaningful defined real order
- Directly reuses comparison operators covered in dedicated depth in an earlier module of this category

---

## 3. Real-World Use Case

A script genuinely sorts a real numeric list of disk usage value ensuring the actual largest consumer appears correctly at the very top.

```bash
du -s /var/log/* | sort -rn | head -5
```

---

## 4. How It Works

![An alphabetic sort is genuinely actually the default a real numeric sort requires the explicit -n flag instead](../images/scripting-sort/1785687405332-314361705.png)

*The essential critical distinction this entire topic is actually built around clarifying*

1. sort genuinely actually reads its real given input comparing every single line against every other real one
2. By genuine real default it orders these lines alphabetically treating "10" as actually real coming before "2"
3. Adding the real -n flag genuinely actually switches to a correct numeric comparison ordering "2" before "10" instead

---

## 5. Syntax

![sort genuinely directly pairs with uniq covered in the very next topic forming a real extremely common combination](../images/scripting-sort/1785687406816-953175610.png)

*A meaningful real direct connection this specific tool actually has to an upcoming one*

```bash
$ sort -n numbers.txt        # genuinely, actually numeric order
$ sort -r names.txt          # genuinely, actually reverse order
$ sort -u names.txt          # genuinely, actually sorts and removes a duplicate
```

- The -u flag genuinely actually combines sort and uniq's core behavior into one single convenient real command
- This directly connects to uniq covered in dedicated depth in the very next topic of this module

---

## 6. Hands-On Example

- Create a genuine simple file containing several real unordered numeric lines
- Sort this genuine file alphabetically first then again numerically comparing the actual real different results
- Add a genuine duplicate line testing sort -u confirming it actually removes this real repeated entry

```bash
$ echo -e "10\n2\n1" | sort
```

---

## 7. Output and its Explanation

```text
1
10
2
```

- This genuine output confirms the real default alphabetic sort placed "10" before "2" a common real surprise
- Adding -n here would instead genuinely correctly order these exact same lines as 1 2 10 numerically

---

## 8. Production Example

Production monitoring scripts commonly sort a genuine real numeric metric identifying the actual top offending resource quickly and reliably.

```bash
ps aux --sort=-%mem | head -10
```

This directly reuses process monitoring covered in dedicated depth in a later module of this category.

---

## 9. Best Practices

- Always use the -n flag when a genuine real actual numeric order is intended avoiding the alphabetic default
- Use sort -u for a genuine combined sort and deduplicate operation rather than two separate real commands
- Combine sort with head or tail covered in later topics of this module extracting only a real needed subset

---

## 10. Common Mistakes

- Forgetting the genuine -n flag for a real numeric sort producing a surprising incorrect alphabetic order instead
- Assuming sort's genuine real default behavior always matches an actual intended and expected ordering

| Mistake | Consequence |
|---|---|
| -n flag forgotten for an intended numeric sort | A genuine real surprising incorrect alphabetic order results instead |
| Default behavior assumed to match the intended order | A genuine real subtle bug from a mismatched actual ordering assumption |

---

## 11. Security Performance & Cost Optimization

sort genuinely actually uses an efficient real algorithm handling even a genuinely very large file reasonably actually quickly.

---

## 12. Limitations

sort genuinely actually requires loading enough of a real given file into memory a genuinely extremely large one may need a real special handling.

sort's locale setting can genuinely subtly affect ordering worth being aware of when comparing results across different real systems.

---

## 13. Debugging & Troubleshooting

![A numeric list sorted incorrectly reveals a real alphabetic sort was genuinely actually used instead of numeric](../images/scripting-sort/1785687408385-521601812.png)

*The correct direct diagnosis for this common revealing real ordering mistake*

| Symptom | Fix |
|---|---|
| A genuine real numeric list was actually sorted incorrectly | an alphabetic sort was used add the -n flag for numeric |
| sort genuinely actually produces an unexpected real order | check for a missing -r if reverse order was genuinely intended |

---

## 14. Key Takeaways

- sort genuinely actually orders a real given set of lines alphabetically by default
- The -n flag genuinely actually switches to a correct real numeric order instead
- sort genuinely directly pairs with uniq covered next forming a common real combination
- An incorrectly sorted numeric list reveals an alphabetic sort was genuinely used instead of numeric
