# Replace a Managed Block

**Topic:** Config Files · **Level 2** (Medium) · **Problem #224** · Full Access

Source: https://algorithmxlr8.io/solve-devops/replace-managed-block

## Task

`~/etc/hosts.app` has a block between `# BEGIN MANAGED` and `# END MANAGED`. Replace the lines inside that block with the lines from `~/new-block.txt`. Keep both marker lines and every line outside the block.

## Checks

Your answer passes when all of these are true:

- [ ] The block holds the new lines and the rest is unchanged

## Hints

<details><summary>Hint 1</summary>

Use a flag in `awk`: print the new block after BEGIN, skip old lines until END.

</details>

<details><summary>Hint 2</summary>

`getline line < file` reads another file inside `awk`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📄 `etc/hosts.app` · mode `644` · 105 bytes
📄 `new-block.txt` · mode `644` · 48 bytes

## Try it

```bash
./lab.sh start replace-managed-block
```
