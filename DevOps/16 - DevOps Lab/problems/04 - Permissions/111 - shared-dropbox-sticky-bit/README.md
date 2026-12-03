# Create a Shared Drop Folder

**Topic:** Permissions · **Level 3** (Hard) · **Problem #111** · Full Access

Source: https://algorithmxlr8.io/solve-devops/shared-dropbox-sticky-bit

## Task

Create `~/dropbox`, a folder where everyone can create files but users can only delete their own files, the same way `/tmp` works. That means full access for everyone plus the sticky bit: mode `1777`.

## Checks

Your answer passes when all of these are true:

- [ ] `dropbox` has mode `1777`

## Hints

<details><summary>Hint 1</summary>

The sticky bit is the leading `1` in a four-digit mode, or `+t` in symbolic mode.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 27 bytes

## Try it

```bash
./lab.sh start shared-dropbox-sticky-bit
```
