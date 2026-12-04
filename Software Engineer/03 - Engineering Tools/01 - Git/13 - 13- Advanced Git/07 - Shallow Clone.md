# Shallow Clone

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/shallow-clone

A shallow clone downloads only recent history. It is the standard choice for CI, where nobody is going to run `git log`.

---

## 1. Limiting the Depth

![Only the most recent commits downloaded](../images/shallow-clone/1785586170957-596627921.png)

```bash
git clone --depth 1 <url>                       # just the tip
git clone --depth 50 <url>
git clone --shallow-since="2026-01-01" <url>
git clone --depth 1 --branch v2.1.0 <url>
```

On a repository with ten years of history this can be the difference between four minutes and four seconds.

---

## 2. Where It Belongs

```yaml
- uses: actions/checkout@v4
  with:
    fetch-depth: 1
```

CI builds the current commit and throws the checkout away. Downloading a decade of history to run the tests once is pure waste.

---

## 3. A Real-Life Analogy

Reading only the last chapter.

Enough to know how it ends. Not enough to answer why any of it happened.

---

## 4. What Does Not Work

```bash
git log                        # only the commits you have
git blame                       # attributes everything to the boundary commit
git bisect                      # nothing to search
git describe --tags             # no tags unless you fetched them
```

A CI step that reads history, such as generating a changelog or computing a version, needs a deeper fetch.

---

## 5. Deepening

```bash
git fetch --deepen 50
git fetch --unshallow          # get everything
git fetch --shallow-since="2026-01-01"
```

`--unshallow` converts it into a normal clone. Useful when you discover mid task that you need the history after all.

---

## 6. Pushing From One

```bash
git push        # works, if the remote has the history you are building on
```

Pushing from a shallow clone is allowed and occasionally rejected when the server cannot connect your commits to what it has. Unshallow first if it complains.

---

## 7. Partial Clone Is Usually Better

```bash
git clone --filter=blob:none <url>        # complete history, fast
```

For a developer machine, partial clone gives you speed without losing anything. Shallow clone is for throwaway checkouts.

---

