# Enable a Commented Setting

**Topic:** Config Files · **Level 1** (Easy) · **Problem #214** · Full Access

Source: https://algorithmxlr8.io/solve-devops/uncomment-a-setting

## Task

Enable compression in `~/config/server.conf` by removing the `#` in front of `compression=on`. The other commented lines must stay commented.

## Checks

Your answer passes when all of these are true:

- [ ] Only `compression=on` was uncommented

## Hints

<details><summary>Hint 1</summary>

Match the full line so other commented settings are not touched.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/server.conf` · mode `644` · 61 bytes

## Try it

```bash
./lab.sh start uncomment-a-setting
```
