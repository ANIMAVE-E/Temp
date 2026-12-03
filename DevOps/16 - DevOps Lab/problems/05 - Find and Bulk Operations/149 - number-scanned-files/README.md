# Rename Files with Sequence Numbers

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #149** · Full Access

Source: https://algorithmxlr8.io/solve-devops/number-scanned-files

## Task

The scanner produced files with random names in `~/scans`. Rename them to `scan-001.png`, `scan-002.png` and so on, numbering them in the order of their current names (default `ls` order).

## Checks

Your answer passes when all of these are true:

- [ ] `scans` now holds `scan-001.png` to `scan-004.png` only
- [ ] Numbering follows the old name order

## Hints

<details><summary>Hint 1</summary>

`printf '%03d' 7` prints `007`.

</details>

<details><summary>Hint 2</summary>

Keep a counter in a variable and increase it with `$((n + 1))`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `scans` · mode `755`
📄 `scans/b07.png` · mode `644` · 8 bytes
📄 `scans/a91.png` · mode `644` · 8 bytes
📄 `scans/d12.png` · mode `644` · 8 bytes
📄 `scans/c55.png` · mode `644` · 8 bytes

## Try it

```bash
./lab.sh start number-scanned-files
```
