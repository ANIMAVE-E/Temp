# Make New Files Private by Default

**Topic:** Environment and Shell Config · **Level 2** (Medium) · **Problem #257** · Full Access

Source: https://algorithmxlr8.io/solve-devops/private-umask

## Task

Set a umask in `~/.bashrc` so that new files are created with mode `600` and new directories with mode `700`. Your checks run in a fresh shell that loads `~/.bashrc`, so changing variables only in your current terminal is not enough.

## Checks

Your answer passes when all of these are true:

- [ ] New files are `600` and new directories `700`

## Hints

<details><summary>Hint 1</summary>

The umask removes bits from the default 666 for files and 777 for directories.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `.bashrc` · mode `644` · 32 bytes

## Try it

```bash
./lab.sh start private-umask
```
