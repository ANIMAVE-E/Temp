# Add Owner Execute with Symbolic Mode

**Topic:** Permissions · **Level 1** (Easy) · **Problem #100** · Full Access

Source: https://algorithmxlr8.io/solve-devops/owner-execute-symbolic

## Task

The three scripts in `~/scripts` have mode `640`. Add execute permission for the owner only, without changing anything else, so each one ends up `740`.

## Checks

Your answer passes when all of these are true:

- [ ] `scripts/build.sh` has mode `740`
- [ ] `scripts/test.sh` has mode `740`
- [ ] `scripts/release.sh` has mode `740`

## Hints

<details><summary>Hint 1</summary>

Symbolic mode uses `u`, `g` and `o` for owner, group and others. `u+x` adds execute for the owner only.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `scripts` · mode `755`
📄 `scripts/test.sh` · mode `640` · 25 bytes
📄 `scripts/build.sh` · mode `640` · 26 bytes
📄 `scripts/release.sh` · mode `640` · 28 bytes

## Try it

```bash
./lab.sh start owner-execute-symbolic
```
