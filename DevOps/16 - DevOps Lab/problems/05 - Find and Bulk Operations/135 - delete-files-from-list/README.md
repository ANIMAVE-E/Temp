# Delete Files Listed in a Text File

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #135** · Full Access

Source: https://algorithmxlr8.io/solve-devops/delete-files-from-list

## Task

A cleanup ticket attached `~/to-delete.txt`, one path per line relative to your home. Delete exactly those files and nothing else.

## Checks

Your answer passes when all of these are true:

- [ ] The 3 listed files are deleted
- [ ] Other files are kept

## Hints

<details><summary>Hint 1</summary>

`xargs` turns lines of input into arguments for a command.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `uploads` · mode `755`
📁 `uploads/tmp` · mode `755`
📄 `uploads/tmp/b.part` · mode `644` · 0 bytes
📄 `uploads/tmp/a.part` · mode `644` · 0 bytes
📄 `uploads/report.csv` · mode `644` · 0 bytes
📁 `uploads/user` · mode `755`
📄 `uploads/user/old-avatar.png` · mode `644` · 0 bytes
📄 `uploads/user/avatar.png` · mode `644` · 0 bytes
📄 `to-delete.txt` · mode `644` · 66 bytes

## Try it

```bash
./lab.sh start delete-files-from-list
```
