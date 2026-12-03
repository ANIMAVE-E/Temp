# Handle Commands with case

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #290** · Full Access

Source: https://algorithmxlr8.io/solve-devops/service-command-case

## Task

Create `~/svc.sh COMMAND` that prints `starting` for `start`, `stopping` for `stop` and `running` for `status`. Any other command prints `unknown command: <command>` and exits with code 1.

## Checks

Your answer passes when all of these are true:

- [ ] `svc.sh` is executable
- [ ] `start`, `stop` and `status` print the right word
- [ ] `./svc.sh restart` prints `unknown command: restart` and exits 1

## Hints

<details><summary>Hint 1</summary>

`case "$1" in a) ...;; b) ...;; *) ...;; esac`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 15 bytes

## Try it

```bash
./lab.sh start service-command-case
```
