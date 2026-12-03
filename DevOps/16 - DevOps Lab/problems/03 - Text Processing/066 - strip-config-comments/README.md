# Show Only the Active Settings

**Topic:** Text Processing · **Level 1** (Easy) · **Problem #66** · Full Access

Source: https://algorithmxlr8.io/solve-devops/strip-config-comments

## Task

`~/etc/redis.conf` is mostly comments. Save only the lines that do not start with `#` to `~/active.conf`, in order.

## Checks

Your answer passes when all of these are true:

- [ ] `active.conf` has the 4 active settings

## Hints

<details><summary>Hint 1</summary>

`^#` matches lines that start with `#`, and `grep -v` keeps the others.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/redis.conf` · mode `644` · 141 bytes

## Try it

```bash
./lab.sh start strip-config-comments
```
