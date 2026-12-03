# Remove Duplicate Keys and Keep the Last Value

**Topic:** Config Files · **Level 3** (Hard) · **Problem #234** · Full Access

Source: https://algorithmxlr8.io/solve-devops/dedupe-keys-last-wins

## Task

`~/etc/app.conf` sets some keys more than once and the app uses the **last** value. Write `~/clean.conf` with each key once, holding its last value, with keys in the order they first appear.

## Checks

Your answer passes when all of these are true:

- [ ] `clean.conf` has each key once with its last value

## Hints

<details><summary>Hint 1</summary>

Remember the first-seen order in one array and the latest value in another.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/app.conf` · mode `644` · 95 bytes

## Try it

```bash
./lab.sh start dedupe-keys-last-wins
```
