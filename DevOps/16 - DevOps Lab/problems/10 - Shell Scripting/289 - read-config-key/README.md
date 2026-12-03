# Read a Key from a Config File

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #289** · Full Access

Source: https://algorithmxlr8.io/solve-devops/read-config-key

## Task

Create `~/getconf.sh FILE KEY` that prints the value of KEY from a `key=value` file. If the key is not in the file, print nothing and exit with code 1.

## Checks

Your answer passes when all of these are true:

- [ ] `getconf.sh` is executable
- [ ] `./getconf.sh app.conf port` prints `8080`
- [ ] Values containing `=` or `:` work
- [ ] A missing key exits 1

## Hints

<details><summary>Hint 1</summary>

`${line#*=}` removes everything up to and including the first `=`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `app.conf` · mode `644` · 68 bytes

## Try it

```bash
./lab.sh start read-config-key
```
