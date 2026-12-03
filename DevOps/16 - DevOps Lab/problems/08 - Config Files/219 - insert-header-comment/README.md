# Insert a Header Comment

**Topic:** Config Files · **Level 1** (Easy) · **Problem #219** · Full Access

Source: https://algorithmxlr8.io/solve-devops/insert-header-comment

## Task

Add the line `# Managed by DevOps, do not edit by hand` as the **first** line of `~/config/nginx.conf`.

## Checks

Your answer passes when all of these are true:

- [ ] The comment is the first line and the rest is unchanged

## Hints

<details><summary>Hint 1</summary>

`sed '1i TEXT'` inserts a line before line 1.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/nginx.conf` · mode `644` · 92 bytes

## Try it

```bash
./lab.sh start insert-header-comment
```
