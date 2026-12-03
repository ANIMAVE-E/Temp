# Prevent Two Copies Running at Once

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #296** · Full Access

Source: https://algorithmxlr8.io/solve-devops/single-instance-lock

## Task

Create `~/job.sh` that uses the directory `~/job.lock` as a lock. If the lock already exists, print `already running` and exit with code 1. Otherwise create the lock, print `done`, remove the lock and exit 0.

## Checks

Your answer passes when all of these are true:

- [ ] `job.sh` is executable
- [ ] Without a lock it prints `done` and removes the lock
- [ ] With an existing lock it prints `already running` and exits 1

## Hints

<details><summary>Hint 1</summary>

`mkdir` is atomic: it fails if the directory already exists, which makes it a simple lock.

</details>

<details><summary>Hint 2</summary>

Remove the lock in an `EXIT` trap.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 15 bytes

## Try it

```bash
./lab.sh start single-instance-lock
```
