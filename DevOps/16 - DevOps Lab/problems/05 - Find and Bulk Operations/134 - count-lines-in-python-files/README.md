# Count Lines in Every Python File

**Topic:** Find and Bulk Operations · **Level 2** (Medium) · **Problem #134** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-lines-in-python-files

## Task

How many lines of Python are in `~/src`? Add up the lines of every `.py` file at any depth and write just the total to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the total line count

## Hints

<details><summary>Hint 1</summary>

`find ... -exec cat {} +` prints all the files one after another.

</details>

<details><summary>Hint 2</summary>

Pipe that into `wc -l`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `src` · mode `755`
📁 `src/tests` · mode `755`
📄 `src/tests/test_user.py` · mode `644` · 27 bytes
📄 `src/README.md` · mode `644` · 292 bytes
📁 `src/app` · mode `755`
📄 `src/app/main.py` · mode `644` · 111 bytes
📁 `src/app/models` · mode `755`
📄 `src/app/models/user.py` · mode `644` · 66 bytes

## Try it

```bash
./lab.sh start count-lines-in-python-files
```
