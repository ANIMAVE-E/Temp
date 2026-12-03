# Count the Files in a Repository

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #16** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-files-in-repo

## Task

How many regular files are inside `~/repo`, counting every subdirectory and hidden files too? Directories themselves do not count.

Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right count

## Hints

<details><summary>Hint 1</summary>

`find DIR -type f` lists every regular file under a directory.

</details>

<details><summary>Hint 2</summary>

`wc -l` counts lines.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `repo` · mode `755`
📄 `repo/.gitignore` · mode `644` · 0 bytes
📁 `repo/tests` · mode `755`
📄 `repo/tests/t3.py` · mode `644` · 0 bytes
📄 `repo/tests/t1.py` · mode `644` · 0 bytes
📄 `repo/tests/t2.py` · mode `644` · 0 bytes
📁 `repo/build` · mode `755`
📁 `repo/docs` · mode `755`
📄 `repo/docs/guide.md` · mode `644` · 0 bytes
📄 `repo/README.md` · mode `644` · 0 bytes
📁 `repo/src` · mode `755`
📁 `repo/src/utils` · mode `755`
📄 `repo/src/utils/y.py` · mode `644` · 0 bytes
📄 `repo/src/utils/x.py` · mode `644` · 0 bytes
📄 `repo/src/a.py` · mode `644` · 0 bytes
📄 `repo/src/c.py` · mode `644` · 0 bytes
📄 `repo/src/d.py` · mode `644` · 0 bytes
📄 `repo/src/b.py` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start count-files-in-repo
```
