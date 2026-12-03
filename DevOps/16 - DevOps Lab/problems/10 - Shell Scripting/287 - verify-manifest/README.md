# Check Files Against a Manifest

**Topic:** Shell Scripting · **Level 2** (Medium) · **Problem #287** · Full Access

Source: https://algorithmxlr8.io/solve-devops/verify-manifest

## Task

Create `~/verify.sh MANIFEST`. MANIFEST lists one path per line. Print every listed path that does not exist, in manifest order, and exit 1 if any are missing. If everything exists, print nothing and exit 0.

## Checks

Your answer passes when all of these are true:

- [ ] `verify.sh` is executable
- [ ] It lists the 2 missing files and exits 1
- [ ] A complete manifest prints nothing and exits 0

## Hints

<details><summary>Hint 1</summary>

Track whether anything was missing in a variable and exit with it.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `manifest.txt` · mode `644` · 67 bytes
📁 `release` · mode `755`
📁 `release/bin` · mode `755`
📄 `release/bin/app` · mode `644` · 0 bytes
📄 `release/VERSION` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start verify-manifest
```
