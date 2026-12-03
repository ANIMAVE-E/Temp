# Replace a Hostname in Every Line

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #74** · Full Access

Source: https://algorithmxlr8.io/solve-devops/replace-hostname-everywhere

## Task

Every line in `~/deploy/hosts.txt` that mentions `staging.example.com` must point to `prod.example.com` instead. Some lines mention it twice. Edit the file in place.

## Checks

Your answer passes when all of these are true:

- [ ] Every `staging.example.com` was replaced

## Hints

<details><summary>Hint 1</summary>

Without the `g` flag `sed` only replaces the first match on each line.

</details>

<details><summary>Hint 2</summary>

Escape the dots with `\.` so they match only a dot.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `deploy` · mode `755`
📄 `deploy/hosts.txt` · mode `644` · 134 bytes

## Try it

```bash
./lab.sh start replace-hostname-everywhere
```
