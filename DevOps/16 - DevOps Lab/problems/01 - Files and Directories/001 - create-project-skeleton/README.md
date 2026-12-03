# Create a Project Skeleton

**Topic:** Files and Directories · **Level 1** (Easy) · **Problem #1**

Source: https://algorithmxlr8.io/solve-devops/create-project-skeleton

## Task

You are setting up a new service on a fresh server. Your home directory `~` only has a `notes.txt` file left by the previous engineer.

Create this layout inside your home directory:

```
webapp/
├── config/
├── logs/
├── src/
│   └── main.py
└── README.md
```

`webapp/src/main.py` and `webapp/README.md` must exist and be empty. Do not delete `notes.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `webapp/config` is a directory
- [ ] `webapp/logs` is a directory
- [ ] `webapp/src` is a directory
- [ ] `webapp/src/main.py` is an empty file
- [ ] `webapp/README.md` is an empty file
- [ ] `notes.txt` is still there

## Hints

<details><summary>Hint 1</summary>

`mkdir -p` creates parent directories when they are missing, and it accepts several paths at once.

</details>

<details><summary>Hint 2</summary>

`touch` creates an empty file when the file does not exist yet.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `notes.txt` · mode `644` · 34 bytes

## Try it

```bash
./lab.sh start create-project-skeleton
```
