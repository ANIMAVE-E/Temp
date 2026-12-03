# Point current at the Latest Release

**Topic:** Files and Directories · **Level 2** (Medium) · **Problem #12** · Full Access

Source: https://algorithmxlr8.io/solve-devops/point-current-release

## Task

Deploys unpack each version into `~/releases/<version>`. The web server serves whatever `~/current` points to, and `~/current` does not exist yet.

Create `~/current` as a symbolic link to the newest release, `~/releases/v1.2.0`.

## Checks

Your answer passes when all of these are true:

- [ ] `current` is a symbolic link
- [ ] `current` leads to `releases/v1.2.0`
- [ ] `current/VERSION` reads `version v1.2.0`

## Hints

<details><summary>Hint 1</summary>

A symbolic link can point to a directory just like it points to a file.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `releases` · mode `755`
📁 `releases/v1.1.0` · mode `755`
📄 `releases/v1.1.0/VERSION` · mode `644` · 15 bytes
📁 `releases/v1.2.0` · mode `755`
📄 `releases/v1.2.0/VERSION` · mode `644` · 15 bytes
📁 `releases/v1.0.0` · mode `755`
📄 `releases/v1.0.0/VERSION` · mode `644` · 15 bytes

## Try it

```bash
./lab.sh start point-current-release
```
