# Feature Toggle Workflow

*Git › 12: Git Workflows*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/feature-toggle-workflow

A feature toggle separates deploying code from releasing behaviour. It is what makes short branches possible for long features.

---

## 1. Code Merged Feature Off

![The same deployed code taking different paths depending on a flag](../images/feature-toggle-workflow/1785586170196-997167688.png)

```javascript
if (flags.isEnabled('new-checkout', user)) {
  return newCheckout(cart);
}
return legacyCheckout(cart);
```

The new code is deployed to production and nobody sees it. Turning it on is a configuration change, not a deployment.

---

## 2. What It Unlocks

- Merging incomplete work without shipping it
- Turning a broken feature off in seconds instead of rolling back
- Releasing to 5 percent of users first
- A/B testing two implementations

---

## 3. A Real-Life Analogy

A shop fitting out a new section behind a screen.

The work happens during opening hours and customers see nothing. Opening it is pulling the screen away, which takes a moment and can be undone.

---

## 4. Gradual Rollout

```javascript
flags.isEnabled('new-checkout', { percentage: 5 });
flags.isEnabled('new-checkout', { userIds: internalStaff });
```

Start with your own team, then a small percentage, watching the error rate at each step. A problem affects a few users rather than everyone.

---

## 5. Faster Than a Rollback

```bash
# rollback: rebuild, redeploy, several minutes
# flag off: a configuration change, seconds
```

During an incident this difference matters a great deal. It is the strongest operational argument for flags.

---

## 6. Remove Them

```bash
grep -rn "isEnabled('" src/ | wc -l
```

Every flag is a branch in the code and a combination to test. A flag that has been fully on for three months is dead code that nobody will dare remove later.

> **Put an expiry on it**
> 
> Record who owns each flag and when it should be gone. Some teams fail the build on a flag past its date.

---

## 7. Kinds of Flag

| Kind | Lifetime |
|---|---|
| Release toggle | Days remove after rollout |
| Experiment | Weeks remove when decided |
| Ops toggle | Permanent a kill switch |
| Permission | Permanent part of the product |

Only the last two should be long lived. Confusing a release toggle for a permanent one is how a codebase ends up with two hundred flags.

---

