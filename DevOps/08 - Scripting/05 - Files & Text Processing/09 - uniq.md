# uniq

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-uniq

uniq genuinely actually removes an adjacent real duplicate requiring genuinely sorted input first with -c genuinely actually counting each occurrence.

This topic covers uniq specifically a genuinely closely related real tool commonly actually paired directly with sort covered in the previous topic.

It directly builds on sort covered in the previous topic since uniq genuinely actually requires its input to already be sorted to work correctly.

The next topic tr covers a genuinely distinct real tool focused specifically on actually translating or deleting an individual given character.

---

## 1. What is It?

uniq genuinely actually removes an adjacent real duplicate requiring sorted input with -c counting occurrences.

- Genuinely actually removes a real adjacent duplicate line keeping only the first distinct actual occurrence
- Requires genuinely actually sorted input first since it only compares an actual immediately adjacent real line

![uniq genuinely actually removes a real adjacent duplicate keeping only the first distinct occurrence](../images/scripting-uniq/1785687409945-640589216.png)

*The core defining behavior this entire topic is actually built around*

---

## 2. Why Do We Need It?

A genuine real script often needs to actually identify or eliminate a repeated duplicate value within a larger actual list.

- Enables a genuine real script to actually identify or eliminate a repeated duplicate value within a list
- Directly reuses sort covered in the previous topic as the genuine required real preprocessing step it needs

---

## 3. Real-World Use Case

A script genuinely counts how many times each real unique IP address appears in an access log using sort piped into uniq -c.

```bash
awk '{print $1}' access.log | sort | uniq -c | sort -rn
```

---

## 4. How It Works

![Unsorted input genuinely actually causes uniq to fail at fully deduplicating a real non-adjacent repeated line](../images/scripting-uniq/1785687411463-770412551.png)

*The essential critical requirement this specific tool actually depends on directly*

1. A script genuinely actually pipes its real given data through sort first ensuring every duplicate is adjacent
2. It genuinely pipes this real sorted output into uniq that compares each actual line only against its neighbor
3. uniq genuinely actually outputs only the first distinct occurrence discarding every real adjacent duplicate

---

## 5. Syntax

![uniq -c genuinely actually counts each distinct occurrence prefixing every real output line with its actual count](../images/scripting-uniq/1785687413152-327359820.png)

*A practical real valuable capability this specific tool actually provides directly*

```bash
$ sort names.txt | uniq -c | sort -rn
      3 alice
      2 bob
      1 carol
```

- This genuine real combination reveals exactly how many times each distinct name actually appears ranked by count
- This directly reuses sort covered in dedicated depth in the previous topic applied here both before and after uniq

---

## 6. Hands-On Example

- Create a genuine simple file containing several real repeated and unsorted lines
- Pipe this genuine file through sort and then uniq confirming the actual real duplicate is correctly removed
- Add the -c flag confirming uniq actually correctly counts each distinct real occurrence as intended

```bash
$ echo -e "b\na\nb\na\na" | sort | uniq -c
```

---

## 7. Output and its Explanation

```text
      3 a
      2 b
```

- This genuine output confirms sort successfully grouped every identical value and uniq -c correctly counted each
- Skipping sort here would instead genuinely actually cause uniq to miss a real non-adjacent duplicate entirely

---

## 8. Production Example

Production log analysis scripts commonly use sort piped into uniq -c to genuinely identify the actual most frequent error message in a real given log.

```bash
grep "ERROR" app.log | sort | uniq -c | sort -rn | head -5
```

This directly reuses log parsing covered in dedicated depth in a later module of this category.

---

## 9. Best Practices

- Always sort a genuine real input before piping it into uniq ensuring every actual duplicate is truly adjacent
- Use uniq -c when a genuine real occurrence count actually matters not merely a real simple deduplication
- Combine uniq -c with a real second sort -rn ranking the actual most frequent value at the very top

---

## 10. Common Mistakes

- Piping a genuinely unsorted real input directly into uniq causing it to actually miss a non-adjacent duplicate
- Forgetting the genuine -c flag when an actual real occurrence count was actually genuinely needed

| Mistake | Consequence |
|---|---|
| Unsorted input piped directly into uniq | uniq genuinely actually misses a real non-adjacent duplicate entirely |
| -c flag forgotten when a count was needed | The genuine real actual occurrence count is silently entirely missing |

---

## 11. Security Performance & Cost Optimization

Combining sort and uniq genuinely actually processes a real large dataset efficiently in a real streaming memory conscious way.

---

## 12. Limitations

uniq genuinely actually compares only an adjacent line requiring sort first unlike a genuine hash-based real deduplication approach.

A genuinely very large sorted file can still take real meaningful time for uniq to fully process from start to finish.

---

## 13. Debugging & Troubleshooting

![A duplicate line left unremoved reveals the input was genuinely actually not sorted first before uniq ran](../images/scripting-uniq/1785687414662-184464660.png)

*The correct direct diagnosis for this common revealing real ordering issue*

| Symptom | Fix |
|---|---|
| uniq genuinely actually left a real duplicate line unremoved | the input was not sorted first pipe it through sort |
| uniq -c genuinely actually shows an unexpected real count | confirm the input was genuinely sorted correctly beforehand |

---

## 14. Key Takeaways

- uniq genuinely actually removes a real adjacent duplicate keeping only the first occurrence
- It genuinely actually requires sorted input first since it only compares an adjacent line
- The -c flag genuinely actually counts each distinct occurrence a valuable real capability
- An unremoved duplicate reveals the input was genuinely actually not sorted before uniq ran
