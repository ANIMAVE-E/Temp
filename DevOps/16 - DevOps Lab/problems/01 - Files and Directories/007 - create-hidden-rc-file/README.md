# Create a Hidden Settings File

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #7** · Full Access

Source: https://algorithmxlr8.io/solve-devops/create-hidden-rc-file

## Task

The CLI tool you are installing reads its settings from a hidden file. Create `~/.apprc` containing exactly one line:

```
theme=dark
```

## Checks

Your answer passes when all of these are true:

- [ ] `.apprc` exists in your home directory
- [ ] `.apprc` contains exactly `theme=dark`

## Hints

<details><summary>Hint 1</summary>

A file whose name starts with a dot is hidden. Use `ls -a` to see it.

</details>

<details><summary>Hint 2</summary>

`echo text > file` writes text into a file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 38 bytes

## Try it

```bash
./lab.sh start create-hidden-rc-file
```
