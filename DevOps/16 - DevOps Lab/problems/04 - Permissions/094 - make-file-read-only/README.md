# Make a File Read-Only for Everyone

**Topic:** Permissions · **Level 1** (Easy) · **Problem #94** · Full Access

Source: https://algorithmxlr8.io/solve-devops/make-file-read-only

## Task

`~/etc/release.lock` must never be edited by accident. Give everyone read access and remove write and execute for everyone, including you (mode `444`).

## Checks

Your answer passes when all of these are true:

- [ ] `etc/release.lock` has mode `444`

## Hints

<details><summary>Hint 1</summary>

4 is read only.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/release.lock` · mode `664` · 14 bytes

## Try it

```bash
./lab.sh start make-file-read-only
```
