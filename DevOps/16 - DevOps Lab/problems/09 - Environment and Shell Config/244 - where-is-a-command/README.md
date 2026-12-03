# Find Where a Command Lives

**Topic:** Environment and Shell Config · **Level 1** (Easy) · **Problem #244** · Full Access

Source: https://algorithmxlr8.io/solve-devops/where-is-a-command

## Task

Write the full path of the `tar` program that your shell runs (for example `/usr/bin/tar`) to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the path to the tar program

## Hints

<details><summary>Hint 1</summary>

`command -v NAME` or `which NAME` prints where a command is found in `PATH`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 34 bytes

## Try it

```bash
./lab.sh start where-is-a-command
```
