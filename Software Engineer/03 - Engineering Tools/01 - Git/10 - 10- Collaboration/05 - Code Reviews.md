# Code Reviews

*Git › 10: Collaboration*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/code-reviews

Review catches bugs and it spreads knowledge. The second one is usually worth more.

---

## 1. What to Look For

![Reading the description the diff then deciding](../images/code-reviews/1785585818763-266657285.png)

- Does it do what the description says
- Will it break anything that already works
- Will someone understand this in six months
- Are the edge cases handled or deliberately ignored
- Are there tests for the behaviour that matters

---

## 2. Read the Description First

```bash
gh pr view 142
gh pr diff 142
```

Reviewing a diff without knowing the intent means you can only comment on style. Understanding the goal is what lets you say this does not handle the empty case.

---

## 3. A Real-Life Analogy

Proofreading a colleague's report.

You are not rewriting it in your own voice. You are checking it says what they meant and that a reader will follow it.

---

## 4. Review Quickly

A pull request waiting two days blocks the author and drifts from main. Most teams find that reviewing within a few hours does more for throughput than anything else they try.

```bash
gh pr list --search "review-requested:@me"
```

---

## 5. Not Everything Is Blocking

```markdown
Blocking: this will throw on an empty array.
Suggestion: extracting this into a helper would read better.
Question: why 30 seconds rather than 10?
Nit: spelling.
```

Labelling the type of comment tells the author what they have to act on. Without it, every comment reads as a demand and review becomes adversarial.

---

## 6. Approve With Comments

If the only remaining points are small, approve and say fix these before merging. Holding a pull request open for a variable name wastes a day for both of you.

```bash
gh pr review 142 --approve --body "Two small things, happy either way"
```

---

## 7. Reviewing Your Own First

```bash
gh pr diff
git diff main
```

Reading your own diff in the review interface catches debug logging, commented out code and the file you did not mean to include. It is the cheapest review available.

---

