# Release Train Workflow

*Git › 12: Git Workflows*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/release-train-workflow

A release train ships on a fixed schedule. Whatever is ready goes; whatever is not waits for the next one.

---

## 1. The Schedule Is Fixed

![A fixed schedule with whatever is ready boarding the train](../images/release-train-workflow/1785586170196-513213019.png)

```bash
# every second Thursday
git checkout -b release/2026-08-14 main
git tag -a v2.14.0
# ships
```

The date does not move for a feature. That is the whole idea, and it is why it is called a train.

---

## 2. Why It Works

Nobody negotiates the date, so nobody rushes something in at the last minute. A feature that misses the train ships two weeks later, which is a small cost.

It also makes release work routine rather than an event, which is where most release mistakes come from.

---

## 3. A Real-Life Analogy

A scheduled train.

It leaves at ten past whether or not you are on the platform. That predictability is what makes the timetable useful to everyone else.

---

## 4. Cut Off Before the Departure

```bash
# Monday: code freeze for Thursday's release
git checkout -b release/2026-08-14 main
# only fixes go in from here
```

A day or two of stabilisation before the train leaves. Anything merged to main after the cut off is on the next train automatically.

---

## 5. Feature Flags Fit Naturally

```javascript
flags.isEnabled('new-checkout')
```

Half finished work rides the train switched off. It means a feature does not have to be complete to be on main, which keeps branches short.

---

## 6. Skipping a Train

```bash
git revert <the merge>        # if something is not ready and is already in
```

If a feature turns out to be broken during stabilisation, revert it and let it catch the next train. Delaying the whole release for one feature is what the model exists to prevent.

---

## 7. Where It Fits

- Mobile apps, where store review adds days to every release
- Large organisations coordinating several teams
- Products where customers expect a predictable schedule

Teams that can deploy safely at any moment usually do better with continuous delivery. The train is for when releasing has real fixed costs.

---

