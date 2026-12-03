# Find the 3 Largest Files

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #139** · Full Access

Source: https://algorithmxlr8.io/solve-devops/three-largest-files

## Task

Find the 3 largest files under `~/data`. Write them to `~/largest.txt` as `<size in bytes> <path>`, with the path relative to your home, largest first.

## Checks

Your answer passes when all of these are true:

- [ ] `largest.txt` lists the 3 largest files

## Hints

<details><summary>Hint 1</summary>

`find -printf '%s %p\n'` prints the size and path of each file.

</details>

<details><summary>Hint 2</summary>

`sort -rn` puts the biggest number first.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📁 `data/b` · mode `755`
📄 `data/b/four.bin` · mode `644` · 700 bytes
📄 `data/b/three.bin` · mode `644` · 42000 bytes
📁 `data/a` · mode `755`
📄 `data/a/one.bin` · mode `644` · 5000 bytes
📄 `data/a/two.bin` · mode `644` · 90000 bytes
📄 `data/five.bin` · mode `644` · 61000 bytes

## Try it

```bash
./lab.sh start three-largest-files
```
