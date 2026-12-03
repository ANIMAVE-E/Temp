# Make a Tool Runnable by Everyone

**Topic:** Permissions · **Level 1** (Easy) · **Problem #98** · Full Access

Source: https://algorithmxlr8.io/solve-devops/tool-runnable-by-everyone

## Task

`~/tools/healthcheck` is a script only you can use (mode `700`). Every user on the box should be able to read and run it, while only you can change it. Set mode `755`.

## Checks

Your answer passes when all of these are true:

- [ ] `tools/healthcheck` has mode `755`

## Hints

<details><summary>Hint 1</summary>

7 is read, write and execute. 5 is read and execute.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `tools` · mode `755`
📄 `tools/healthcheck` · mode `700` · 20 bytes

## Try it

```bash
./lab.sh start tool-runnable-by-everyone
```
