# Add a Server to an Upstream Block

**Topic:** Config Files · **Level 3** (Hard) · **Problem #237** · Full Access

Source: https://algorithmxlr8.io/solve-devops/add-upstream-server

## Task

Add `    server web-4:8080;` (4 spaces of indentation) to `~/config/nginx.conf` as the last line inside the `upstream backend { ... }` block, right before its closing `}`. The `server { ... }` block below must not change.

## Checks

Your answer passes when all of these are true:

- [ ] `web-4` is the last server in the upstream block

## Hints

<details><summary>Hint 1</summary>

Limit the edit to the range from `upstream backend` to the first line that is just `}`.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/nginx.conf` · mode `644` · 148 bytes

## Try it

```bash
./lab.sh start add-upstream-server
```
