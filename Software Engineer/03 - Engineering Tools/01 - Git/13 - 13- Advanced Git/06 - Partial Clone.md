# Partial Clone

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/partial-clone

A partial clone downloads the commit graph without all the file contents, fetching those only when you actually need them.

---

## 1. Filtering Blobs

![Commits and trees downloaded with file contents left on the server](../images/partial-clone/1785586170957-874895733.png)

```bash
git clone --filter=blob:none <url>
git clone --filter=blob:limit=1m <url>        # skip blobs over 1 MB
git clone --filter=tree:0 <url>                # trees too, the most aggressive
```

You get every commit and every tree, so `git log` works normally. File contents arrive when a command needs them.

---

## 2. What Changes

```bash
git log                      # fast, no blobs needed
git checkout abc1234          # fetches the blobs for that tree
git blame src/app.js          # fetches every version of the file, slow
```

Anything that reads history's file contents will fetch on demand and may pause. Anything that only reads commits is unaffected.

---

## 3. A Real-Life Analogy

A library catalogue rather than the books.

You can search everything, see what exists and follow references. Requesting an actual book takes a moment, and you only do it for the ones you read.

---

## 4. Against Shallow Clone

|  | Partial clone | Shallow clone |
|---|---|---|
| History | Complete | Truncated |
| Can fetch more later | Automatically | With --unshallow |
| log and bisect | Work fully | Limited |
| Best for | Developers | CI |

Partial clone is what you want on a developer machine, because nothing is actually missing.

---

## 5. It Needs an Online Connection

```bash
git checkout old-branch
# fatal: unable to fetch, and you are on a train
```

A missing blob has to be fetched from the server. Offline work on parts of the history you have not touched will fail.

---

## 6. Filling It In

```bash
git fetch --refetch                        # re-fetch with current filters
git rev-list --objects --all --missing=print | head
```

That second command lists which objects are absent locally, which is useful when diagnosing an unexpected fetch.

---

## 7. Server Support

```bash
git config uploadpack.allowFilter true        # on the server
```

The host has to allow it. GitHub, GitLab and Azure DevOps all do; a plain self hosted Git server needs this setting turned on.

---

