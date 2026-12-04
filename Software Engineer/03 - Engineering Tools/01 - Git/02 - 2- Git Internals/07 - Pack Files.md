# Pack Files

*Git › 2: Git Internals*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/pack-files

Git starts by writing every object as its own file. That is simple and it does not scale, so objects are eventually collected into pack files.

---

## 1. Loose Against Packed

![Individual object files against many objects in one pack](../images/pack-files/1785572947301-212208399.png)

```bash
git count-objects -vH
count: 42
size: 168.00 KiB
in-pack: 18420
size-pack: 24.51 MiB
```

`count` is loose objects. `in-pack` is how many are inside pack files. A healthy repository has most of its objects packed.

---

## 2. Why Packing Helps

Ten thousand loose objects is ten thousand files. Every one has file system overhead and none of them are compressed against each other.

A pack stores them together, compressed, with similar objects stored as differences. A repository can shrink by ninety percent when packed.

---

## 3. A Real-Life Analogy

Loose papers against a bound volume.

Loose pages are easy to add and take up a drawer. Binding them takes effort once and the result fits on a shelf.

---

## 4. When It Happens

```bash
git gc                    # pack now
git gc --auto             # pack only if there is enough loose material
git repack -ad            # repack everything into one pack
```

Git runs `gc --auto` after various commands when loose objects exceed a threshold. You rarely need to run it by hand.

---

## 5. Inside a Pack

```bash
ls .git/objects/pack/
pack-a3f9c2d....pack     # the objects
pack-a3f9c2d....idx      # an index for fast lookup

git verify-pack -v .git/objects/pack/pack-*.idx | head
```

The index makes random access fast. Without it, finding one object would mean scanning the whole pack.

---

## 6. Operationally

On a large repository, packing is the difference between a clone that takes a minute and one that takes twenty.

```bash
git gc --aggressive --prune=now     # slow, thorough
git repack -adf --depth=250 --window=250
```

`--aggressive` recomputes deltas from scratch. It can take hours on a big repository and it is worth running once after a large history rewrite.

> **Do not run aggressive gc routinely**
> 
> It discards existing delta chains and recalculates them that is expensive and usually gains very little. Normal gc is enough for everyday maintenance.

---

## 7. Packs on the Wire

A clone or fetch sends a pack file. The server builds one containing exactly the objects you are missing.

This is why a fetch of one small commit is fast even on a huge repository. The server knows what you have from what you tell it, and sends only the difference.

---

