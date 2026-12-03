# Collect Every PDF in One Folder

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #138** · Full Access

Source: https://algorithmxlr8.io/solve-devops/collect-all-pdfs

## Task

PDF invoices are scattered across `~/inbox`. Copy every `.pdf` file from anywhere under `~/inbox` into `~/collected` (create it), all in one flat folder. Leave the originals.

## Checks

Your answer passes when all of these are true:

- [ ] `collected` has the 3 PDFs
- [ ] `collected` holds nothing else
- [ ] The originals are still in `inbox`

## Hints

<details><summary>Hint 1</summary>

`find ... -exec cp {} collected/ \;` copies each match.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `inbox` · mode `755`
📁 `inbox/2026` · mode `755`
📁 `inbox/2026/10` · mode `755`
📄 `inbox/2026/10/inv-102.pdf` · mode `644` · 26 bytes
📁 `inbox/2026/09` · mode `755`
📄 `inbox/2026/09/inv-101.pdf` · mode `644` · 26 bytes
📁 `inbox/misc` · mode `755`
📄 `inbox/misc/readme.txt` · mode `644` · 5 bytes
📄 `inbox/misc/inv-103.pdf` · mode `644` · 23 bytes

## Try it

```bash
./lab.sh start collect-all-pdfs
```
