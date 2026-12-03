# Which Config Has a Password?

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #39** · Full Access

Source: https://algorithmxlr8.io/solve-devops/which-file-has-password

## Task

A security scan says one file in `~/configs` contains a plain-text `password=` entry. Find it and write only its file name (for example `app.conf`) to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` names the right file

## Hints

<details><summary>Hint 1</summary>

`grep -l` prints only the names of the files that match.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `configs` · mode `755`
📄 `configs/db.conf` · mode `644` · 43 bytes
📄 `configs/app.conf` · mode `644` · 20 bytes
📄 `configs/cache.conf` · mode `644` · 28 bytes
📄 `configs/queue.conf` · mode `644` · 35 bytes

## Try it

```bash
./lab.sh start which-file-has-password
```
