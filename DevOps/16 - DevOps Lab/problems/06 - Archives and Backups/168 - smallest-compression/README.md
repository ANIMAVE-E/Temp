# Which Compression Is Smallest?

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #168** · Full Access

Source: https://algorithmxlr8.io/solve-devops/smallest-compression

## Task

Compress `~/data/big.txt` three ways, keeping the original each time: gzip (`big.txt.gz`), bzip2 (`big.txt.bz2`) and xz (`big.txt.xz`). Then write the extension of the smallest result (`gz`, `bz2` or `xz`) to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] All three compressed files exist
- [ ] `answer.txt` names the smallest one

## Hints

<details><summary>Hint 1</summary>

Each tool supports `-k` to keep the original.

</details>

<details><summary>Hint 2</summary>

`stat -c '%s %n'` prints size and name. Sort numerically and take the first line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/big.txt` · mode `644` · 169293 bytes

## Try it

```bash
./lab.sh start smallest-compression
```
