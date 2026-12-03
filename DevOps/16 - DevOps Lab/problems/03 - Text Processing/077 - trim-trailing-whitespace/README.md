# Trim Trailing Whitespace

**Topic:** Text Processing · **Level 2** (Medium) · **Problem #77** · Full Access

Source: https://algorithmxlr8.io/solve-devops/trim-trailing-whitespace

## Task

The linter fails on trailing spaces and tabs in `~/src/app.py`. Remove all whitespace at the end of every line, in place. Do not touch indentation at the start of lines.

## Checks

Your answer passes when all of these are true:

- [ ] No line ends with a space or tab
- [ ] Indentation was kept

## Hints

<details><summary>Hint 1</summary>

`[[:space:]]*$` matches any run of spaces or tabs at the end of a line.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `src` · mode `755`
📄 `src/app.py` · mode `644` · 47 bytes

## Try it

```bash
./lab.sh start trim-trailing-whitespace
```
