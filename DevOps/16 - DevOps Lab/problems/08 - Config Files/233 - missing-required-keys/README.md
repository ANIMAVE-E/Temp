# Check a Config for Missing Keys

**Topic:** Config Files · **Level 3** (Hard) · **Problem #233** · Full Access

Source: https://algorithmxlr8.io/solve-devops/missing-required-keys

## Task

`~/required.txt` lists every key the app needs. `~/app.env` has `KEY=value` lines. Write every required key that is not set in `app.env`, sorted, to `~/missing.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `missing.txt` lists the missing keys

## Hints

<details><summary>Hint 1</summary>

Turn `app.env` into a sorted list of keys, then use `comm` to find required keys that are not in it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `required.txt` · mode `644` · 57 bytes
📄 `app.env` · mode `644` · 76 bytes

## Try it

```bash
./lab.sh start missing-required-keys
```
