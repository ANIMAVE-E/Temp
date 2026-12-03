# Add a Header Line to Every Script

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #146** · Full Access

Source: https://algorithmxlr8.io/solve-devops/add-header-to-scripts

## Task

Config management needs every `.sh` file under `~/scripts` (at any depth) to have the line `# Managed by Ansible` as its **second** line, right after the `#!/bin/bash` line. The rest of each file must stay the same.

## Checks

Your answer passes when all of these are true:

- [ ] `scripts/deploy/up.sh` has the header on line 2
- [ ] `scripts/deploy/down.sh` has the header on line 2
- [ ] `scripts/db/backup.sh` has the header on line 2

## Hints

<details><summary>Hint 1</summary>

`sed '1a TEXT'` appends a line after line 1.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `scripts` · mode `755`
📁 `scripts/db` · mode `755`
📄 `scripts/db/backup.sh` · mode `644` · 38 bytes
📁 `scripts/deploy` · mode `755`
📄 `scripts/deploy/up.sh` · mode `644` · 38 bytes
📄 `scripts/deploy/down.sh` · mode `644` · 40 bytes

## Try it

```bash
./lab.sh start add-header-to-scripts
```
