# Find the Variables a Script Adds

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #268** · Full Access

Source: https://algorithmxlr8.io/solve-devops/variables-added-by-script

## Task

`~/setup-env.sh` exports a few variables. Write the names of the environment variables that exist after sourcing it but did not exist before, sorted, one per line, to `~/new-vars.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `new-vars.txt` lists the 3 exported variables

## Hints

<details><summary>Hint 1</summary>

Save the variable names before and after with `env | cut -d= -f1 | sort`, then compare with `comm`.

</details>

<details><summary>Hint 2</summary>

Run the sourcing in a subshell `( ... )` so your own shell is not changed.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `setup-env.sh` · mode `644` · 103 bytes

## Try it

```bash
./lab.sh start variables-added-by-script
```
