# Override Defaults with Production Values

**Topic:** Config Files · **Level 3** (Hard) · **Problem #231** · Full Access

Source: https://algorithmxlr8.io/solve-devops/merge-env-overrides

## Task

`~/config/defaults.env` holds default `KEY=value` settings and `~/config/prod.env` holds production overrides plus some production-only keys. Write `~/final.env` with every key from both files, using the production value when a key is in both, sorted by key.

## Checks

Your answer passes when all of these are true:

- [ ] `final.env` has the merged settings, sorted

## Hints

<details><summary>Hint 1</summary>

Read both files in one `awk` run. A later file overwrites the array entry for a key.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/defaults.env` · mode `644` · 48 bytes
📄 `config/prod.env` · mode `644` · 58 bytes

## Try it

```bash
./lab.sh start merge-env-overrides
```
