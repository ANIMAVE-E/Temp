# Review Comments

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/review-comments

How a comment is written decides whether it gets acted on or argued with. This is a writing skill more than a technical one.

---

## 1. Say Which Kind It Is

![Blocking suggestion and question comments](../images/review-comments/1785585818763-770729299.png)

```markdown
**Blocking:** this will throw when items is empty.
**Suggestion:** a map would read better than the loop here.
**Question:** is the retry intentional, or left over from debugging?
**Nit:** typo in the comment.
```

Four words of prefix and the author knows exactly what they have to do.

---

## 2. Comment on the Code

```markdown
# not this
You always forget the null check.

# this
This will throw if user is null. Does the caller guarantee it is set?
```

The second version is about the line. The first is about the person, and it turns a technical point into something to be defensive about.

---

## 3. A Real-Life Analogy

Notes in the margin of a draft.

Unclear, rephrase is useful. Bad writing is not. The difference is whether the note tells the author what to do next.

---

## 4. Explain Why

```markdown
# weak
Use a Map here.

# useful
A Map would make this O(1) instead of O(n) on lookup.
With 10k users the current version takes about 2 seconds.
```

A reason turns an instruction into information. It also lets the author disagree with evidence rather than by feel.

---

## 5. Suggested Changes

```markdown
```suggestion
const total = items.reduce((sum, i) => sum + i.price, 0);
```
```

On GitHub the author can apply this with one click. For a small concrete change it is far faster than describing it in prose.

---

## 6. Say What Is Good

```markdown
This error handling is much clearer than what we had before.
```

Review that only ever points at problems trains people to dread it. Noticing something done well costs one line and changes how the whole process feels.

---

## 7. Move Long Discussions

If a thread reaches five replies, the comment box is the wrong medium. A ten minute call settles it and someone can post the conclusion back.

```markdown
Let us talk about this rather than keep going here. Summary will go back in the thread.
```

---

