# Collect Errors and Criticals

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #47** · Full Access

Source: https://algorithmxlr8.io/solve-devops/errors-and-criticals

## Task

Save every line of `~/logs/platform.log` that contains `ERROR` or `CRITICAL` to `~/urgent.txt`, keeping the original order.

## Checks

Your answer passes when all of these are true:

- [ ] `urgent.txt` has every ERROR and CRITICAL line in order

## Hints

<details><summary>Hint 1</summary>

`grep -E` enables extended regular expressions, where `A|B` means A or B.

</details>

<details><summary>Hint 2</summary>

You can also pass two patterns with `-e A -e B`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/platform.log` · mode `644` · 186 bytes

## Try it

```bash
./lab.sh start errors-and-criticals
```
