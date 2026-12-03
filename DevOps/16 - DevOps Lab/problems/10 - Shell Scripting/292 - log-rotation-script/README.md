# Write a Log Rotation Script

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #292** · Full Access

Source: https://algorithmxlr8.io/solve-devops/log-rotation-script

## Task

Create `~/rotate.sh DIR`. For every `NAME.log` in DIR: delete `NAME.log.3`, rename `.2` to `.3`, `.1` to `.2`, then `NAME.log` to `NAME.log.1`, and finally create a new empty `NAME.log`. Missing older files are simply skipped.

## Checks

Your answer passes when all of these are true:

- [ ] `rotate.sh` is executable
- [ ] `app.log` rotated through `.1`, `.2`, `.3`
- [ ] `web.log` rotated with no older files

## Hints

<details><summary>Hint 1</summary>

Rotate from the oldest file to the newest so nothing gets overwritten.

</details>

<details><summary>Hint 2</summary>

`: > file` creates an empty file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/app.log.1` · mode `644` · 5 bytes
📄 `logs/app.log.3` · mode `644` · 5 bytes
📄 `logs/web.log` · mode `644` · 4 bytes
📄 `logs/app.log` · mode `644` · 6 bytes
📄 `logs/app.log.2` · mode `644` · 5 bytes

## Try it

```bash
./lab.sh start log-rotation-script
```
