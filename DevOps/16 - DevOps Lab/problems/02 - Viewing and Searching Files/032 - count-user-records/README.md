# Count the Lines in a File

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #32** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-user-records

## Task

`~/data/users.txt` has one user per line. How many users are there? Write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the line count

## Hints

<details><summary>Hint 1</summary>

`wc -l` counts lines. Redirecting the file into it with `<` prints only the number, without the file name.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `data` · mode `755`
📄 `data/users.txt` · mode `644` · 1036 bytes

## Try it

```bash
./lab.sh start count-user-records
```
