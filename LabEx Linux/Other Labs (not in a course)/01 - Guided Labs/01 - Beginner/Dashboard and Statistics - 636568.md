# Dashboard and Statistics

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Elevated Privileges, Network Connection Inspection, Service Control, Connectivity Testing |
| Lab page | [https://labex.io/labs/dashboard-and-statistics-636568](https://labex.io/labs/dashboard-and-statistics-636568) |

> In this lab, you will learn how to enable and configure the HAProxy statistics dashboard to monitor server traffic and health in real-time.

## Steps

1. Introduction
2. Configure the Listener *(checked)*
3. Bind the Port *(checked)*
4. Enable the Dashboard *(checked)*
5. Restart HAProxy *(checked)*
6. Access the Dashboard *(checked)*
7. Summary

---

## 1. Introduction

Imagine you are driving a car. You need a dashboard to see how fast you are going and if the engine is healthy.

**HAProxy** includes a built-in **statistics dashboard**. It gives operators visibility into traffic flow, backend health, and connection activity.

This introduces the observability side of load balancing. A proxy is not only a traffic switch; it is also a valuable observation point because every request passes through it.

- How many people are visiting.
- Which servers are working directly.
- If any errors are happening.

In this lab, you will learn how to enable this dashboard. It is hidden by default for security, so you will:

1. Create a special listner.
2. Assign it a port.
3. Enable the visual page.

## 2. Configure the Listener

To enable the dashboard, we need to add a new section to the HAProxy configuration file.

The `listen` section works well here because the stats page behaves like a small built-in service exposed by HAProxy itself.

The file is located at `/etc/haproxy/haproxy.cfg`.

Open it with the `nano` text editor:

```bash
sudo nano /etc/haproxy/haproxy.cfg
```

Scroll all the way to the bottom. You can use the `Arrow Keys` or `Page Down`.

At the very end of the file, type this line:

```plaintext
listen stats
```

This tells HAProxy: "I want to create a new service group called **stats**."

Keep the file open! We will add more details to this group in the next steps.

*This step is checked by the lab.*

## 3. Bind the Port

Just like a web server needs a port (like 80) to listen for visitors, our dashboard needs a port too. Since port 80 is busy with our main website traffic, we will use a different one. Port **8404** is commonly used for this purpose.

Separating the stats interface onto its own port is also a security and operations convention. It keeps administrative visibility distinct from normal application traffic.

Inside the `listen stats` block you just started, add the `bind` line.

It should look like this (use spaces to indent):

```plaintext
    bind *:8404
```

**What does this mean?**

- `*`: Listen on every network interface (WiFi, Ethernet, etc.).
- `8404`: The specific door number for the dashboard.

Your file end should now look like:

```plaintext
listen stats
    bind *:8404
```

*This step is checked by the lab.*

## 4. Enable the Dashboard

We have the port (door) open, but what is behind it? We need to tell HAProxy to actually serve the statistics webpage there.

This highlights that listening on a port and serving useful behavior are different parts of the configuration. Binding creates the entry point; stats directives define what the client receives there.

Add these three lines to your `listen stats` block:

```plaintext
    stats enable
    stats uri /stats
    stats refresh 10s
```

**Let's decode this:**

- `stats enable`: "Turn the dashboard on."
- `stats uri /stats`: "Put it at the address `/stats`." (So the full address is `localhost:8404/stats`).
- `stats refresh 10s`: "Update the numbers on the screen every 10 seconds."

Your final block should look exactly like this:

```plaintext
listen stats
    bind *:8404
    stats enable
    stats uri /stats
    stats refresh 10s
```

Now, save your work:

1. Press `Ctrl+O` then `Enter` (Save).
2. Press `Ctrl+X` (Exit).

*This step is checked by the lab.*

## 5. Restart HAProxy

We changed the configuration, but the running program doesn't know that yet. We need to restart it to load the new settings.

Run this command:

```bash
sudo service haproxy restart
```

Then, quickly check if it started back up correctly using `status`:

```bash
sudo service haproxy status
```

You are looking for the green light: `active (running)`. If it says "failed", check your spelling in the config file.

*This step is checked by the lab.*

## 6. Access the Dashboard

The dashboard is now live! Since we are in a text-based terminal, we cannot see the pretty graphs, but we can verify it is reachable.

We use `curl` again. This time, we use the flag `-I` (Capital i). This tells `curl`: "Don't show me the whole page content, just show me the Headline (Headers)."

```bash
curl -I http://localhost:8404/stats
```

You should see a line saying `HTTP/1.1 200 OK`.

- **200 OK** is web-speak for "Success! I found the page."

If you want to see the HTML page of the dashboard, you can click **+** in the top left corner and select **Web Service**.

Input `8404` in the **Port** field and click **Add**. Then, append `/stats` to the URL.

![Dashboard](../../../images/636568/20260114-09-23-25-zspBVbU2.png)

If you see a lot of HTML text, Congratulations! Your monitoring dashboard is up and running.

*This step is checked by the lab.*

## 7. Summary

In this lab, you successfully built a "Cockpit" for your server.

You learned how to:

1. Add a **Statistics Listener** to HAProxy.
2. Bind it to a specific port (**8404**) so it doesn't interfere with main traffic.
3. Enable the dashboard URI so you can see what's happening.

In a real job, you would open this page in your web browser to watch your traffic distribution live!

