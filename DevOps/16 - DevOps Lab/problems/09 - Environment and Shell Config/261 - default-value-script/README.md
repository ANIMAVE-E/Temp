# Use a Default Value for a Variable

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #261** · Full Access

Source: https://algorithmxlr8.io/solve-devops/default-value-script

## Task

Create an executable script `~/bin/greeting` that prints `Hello, $NAME`, using `world` when `NAME` is unset or empty. So `NAME=Asha ~/bin/greeting` prints `Hello, Asha` and plain `~/bin/greeting` prints `Hello, world`.

## Checks

Your answer passes when all of these are true:

- [ ] With `NAME=Asha` it prints `Hello, Asha`
- [ ] Without `NAME` it prints `Hello, world`
- [ ] With an empty `NAME` it prints `Hello, world`

## Hints

<details><summary>Hint 1</summary>

`${NAME:-default}` uses `default` when `NAME` is unset or empty.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `bin` · mode `755`

## Try it

```bash
./lab.sh start default-value-script
```
