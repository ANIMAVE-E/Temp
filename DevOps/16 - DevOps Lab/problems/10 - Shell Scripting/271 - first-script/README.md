# Write Your First Script

**Topic:** Shell Scripting · **Level 1** (Easy) · **Problem #271** · Full Access

Source: https://algorithmxlr8.io/solve-devops/first-script

## Task

Create an executable script `~/hello.sh` that prints exactly `Hello, DevOps!`.

## Checks

Your answer passes when all of these are true:

- [ ] `hello.sh` is executable
- [ ] `./hello.sh` prints `Hello, DevOps!`

## Hints

<details><summary>Hint 1</summary>

Write multi-line scripts with a heredoc: `cat > file.sh <<'EOF'`, then the lines, then `EOF` on its own line.

</details>

<details><summary>Hint 2</summary>

Start the script with `#!/bin/bash` and make it executable with `chmod +x`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 17 bytes

## Try it

```bash
./lab.sh start first-script
```
