# Remove a Dangerous setuid Bit

**Topic:** Permissions · **Level 3** (Hard) · **Problem #117** · Full Access

Source: https://algorithmxlr8.io/solve-devops/remove-setuid-bit

## Task

`~/opt/tools/runner` was shipped with the setuid bit (mode `4755`). Remove only the setuid bit so the file ends up `755`.

## Checks

Your answer passes when all of these are true:

- [ ] `opt/tools/runner` has mode `755`

## Hints

<details><summary>Hint 1</summary>

`chmod u-s` clears the setuid bit.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `opt` · mode `755`
📁 `opt/tools` · mode `755`
📄 `opt/tools/runner` · mode `4755` · 21 bytes

## Try it

```bash
./lab.sh start remove-setuid-bit
```
