# systemctl restart

*Linux › 18: Service Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/systemctl-restart

`systemctl restart` stops a service and starts it again. It is the command people reach for after every config change, and often `reload` would be better.

---

## 1. Restart Against Reload

![restart dropping connections while reload keeps them](../images/systemctl-restart/1785570108433-503019763.png)

```bash
sudo systemctl restart nginx     # full stop and start
sudo systemctl reload nginx      # reread config, keep serving
```

`restart` kills the process. Every connection in progress fails.

`reload` signals the service to reread its configuration while it keeps running. On a busy site the difference is visible to users.

---

## 2. The Safe Middle Ground

```bash
sudo systemctl reload-or-restart nginx
```

This reloads if the service supports it and restarts if it does not. It is the right command in a deployment script that runs against several different services.

---

## 3. A Real-Life Analogy

Restarting an engine against adjusting it while it runs.

Both apply the change. One of them stops the vehicle in the middle of the road first.

---

## 4. Test the Config First

```bash
sudo nginx -t                    # check the syntax
sudo systemctl reload nginx      # only if that passed
```

Most services can validate their configuration without applying it. Doing that first means a typo produces an error message rather than a service that will not come back up.

```bash
sudo nginx -t && sudo systemctl reload nginx
```

> **The habit that avoids outages**
> 
> Never restart a service with an unvalidated config. The service stops fails to start and now the site is down for as long as it takes you to find the typo.

---

## 5. Restart Is Not a Fix

Restarting clears the symptom of a memory leak or a stuck connection pool. It does not address why.

A service that needs a nightly restart to stay healthy has a bug. The restart is a workaround and it is worth being honest about that rather than adding it to cron and forgetting.

---

## 6. Automatic Restarts

```bash
# in the unit file
[Service]
Restart=on-failure
RestartSec=5s
```

systemd can restart a service automatically when it crashes. That is genuinely useful and it can also mask a crash loop, since the service appears to be running whenever you look.

```bash
systemctl status myapp | grep -i restart
journalctl -u myapp | grep -c Started
```

A large count of start messages in a short period is a crash loop wearing a disguise.

---

## 7. Restarting Everything

```bash
sudo systemctl daemon-reload        # after editing a unit file
sudo systemctl restart myapp
```

Editing a unit file is not the same as changing a service's own config. systemd caches unit files, so `daemon-reload` is required before the change takes effect.

Forgetting it means your edit appears to do nothing, which is a confusing ten minutes.

---

