# Disable a Feature Flag

**Topic:** Config Files · **Level 1** (Easy) · **Problem #213** · Full Access

Source: https://algorithmxlr8.io/solve-devops/comment-out-feature-flag

## Task

Beta features are breaking checkout. Comment out the line `enable_beta=true` in `~/config/flags.conf` by putting `#` in front of it. Leave the other lines alone.

## Checks

Your answer passes when all of these are true:

- [ ] Only `enable_beta=true` is commented out

## Hints

<details><summary>Hint 1</summary>

In `sed`, `&` in the replacement stands for the whole matched text.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/flags.conf` · mode `644` · 75 bytes

## Try it

```bash
./lab.sh start comment-out-feature-flag
```
