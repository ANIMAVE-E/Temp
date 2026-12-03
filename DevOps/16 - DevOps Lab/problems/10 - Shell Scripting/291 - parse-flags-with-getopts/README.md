# Handle Command-Line Flags

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #291** · Full Access

Source: https://algorithmxlr8.io/solve-devops/parse-flags-with-getopts

## Task

Create `~/deploy.sh -e ENV -v VERSION [-d]`. It prints `deploying VERSION to ENV`, or `dry run: deploying VERSION to ENV` when `-d` is given. If `-e` or `-v` is missing, it prints `usage: deploy.sh -e ENV -v VERSION [-d]` to standard error and exits with code 2. Flags can come in any order.

## Checks

Your answer passes when all of these are true:

- [ ] `deploy.sh` is executable
- [ ] `-e prod -v 1.4.0` prints `deploying 1.4.0 to prod`
- [ ] `-d -v 2.0 -e staging` prints the dry run line
- [ ] Missing `-v` prints usage to stderr and exits 2

## Hints

<details><summary>Hint 1</summary>

`getopts 'e:v:d' opt` parses flags. A colon after a letter means it takes a value in `$OPTARG`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 18 bytes

## Try it

```bash
./lab.sh start parse-flags-with-getopts
```
