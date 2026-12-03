# Change a Value on One Matching Line

**Topic:** Config Files · **Level 2** (Medium) · **Problem #223** · Full Access

Source: https://algorithmxlr8.io/solve-devops/change-matching-line-only

## Task

In `~/config/upstreams.conf`, give `web-2` more traffic: set its `weight` to `5`. The other servers keep `weight=1`.

## Checks

Your answer passes when all of these are true:

- [ ] Only `web-2` has `weight=5`

## Hints

<details><summary>Hint 1</summary>

Put an address before `s` in `sed` to only edit lines that match it: `/web-2/ s/.../.../`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/upstreams.conf` · mode `644` · 66 bytes

## Try it

```bash
./lab.sh start change-matching-line-only
```
