# Disable a Whole Section

**Topic:** Config Files · **Level 3** (Hard) · **Problem #238** · Full Access

Source: https://algorithmxlr8.io/solve-devops/comment-out-ini-section

## Task

Comment out every line of the `[legacy]` section in `~/config/app.ini`, including the `[legacy]` header itself, by putting `#` at the start. Blank lines stay blank, and the other sections must not change.

## Checks

Your answer passes when all of these are true:

- [ ] Only the `[legacy]` section is commented out

## Hints

<details><summary>Hint 1</summary>

Track whether you are inside the section with a flag that changes at every `[section]` line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.ini` · mode `644` · 86 bytes

## Try it

```bash
./lab.sh start comment-out-ini-section
```
