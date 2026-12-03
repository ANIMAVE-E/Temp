# Restore a Renamed Config

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #4** · Full Access

Source: https://algorithmxlr8.io/solve-devops/rename-old-config

## Task

Someone renamed the app config to `~/app/config.yml.old` during a test and forgot to rename it back. The app expects `~/app/config.yml`.

Rename the file back. The content must not change.

## Checks

Your answer passes when all of these are true:

- [ ] `app/config.yml` exists
- [ ] Its content is unchanged
- [ ] `app/config.yml.old` is gone

## Hints

<details><summary>Hint 1</summary>

Renaming a file is the same as moving it to a new name with `mv`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `app` · mode `755`
📄 `app/config.yml.old` · mode `644` · 38 bytes

## Try it

```bash
./lab.sh start rename-old-config
```
