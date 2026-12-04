# Custom Error Pages

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Connectivity Testing, Directory Navigation, File Creation, File Metadata, Terminal File Editing, Service Control, File Viewing |
| Lab page | [https://labex.io/labs/custom-error-pages-636526](https://labex.io/labs/custom-error-pages-636526) |

> In this lab, you will learn how to configure Nginx to serve custom error pages, specifically focusing on handling 404 Not Found errors gracefully to improve user experience.

## Steps

1. Introduction
2. Design the Error Page *(checked)*
3. Configure Nginx to Use the Custom Page *(checked)*
4. Trigger a 404 Error *(checked)*
5. Verify the Response Content *(checked)*
6. Summary

---

## 1. Introduction

Have you ever clicked a broken link and landed on a plain, ugly page that just says "404 Not Found"? It's frustrating and not very helpful.

In this lab, you will learn how to improve this by creating a **custom error page**.

HTTP error codes such as `404` are part of the web's standard response language. A `404 Not Found` response means the server is reachable, but the requested resource does not exist at that path.

That distinction matters. A 404 is not a server crash. It means the server worked well enough to process the request and deliberately report that the resource was not found.

Think of a standard 404 page as a generic road sign that just says "DEAD END". A *custom* 404 page is like a polite, branded sign that says "Sorry, the road is closed here, but here is a map to get you back on track."

You will:

1. Design your own "Page Not Found" sign (an HTML file).
2. Teach Nginx to show this sign automatically whenever a user gets lost.
3. Test it to ensure it provides a better experience.

## 2. Design the Error Page

In this step, you will create the HTML file that Nginx will show when an error occurs. Nginx on Ubuntu typically serves files from the `/var/www/html` directory, so we will place our new file there.

Custom error pages are a good example of separating response status from response content. The status code can remain 404 while the body shown to the user is fully customized.

First, navigate to the web root directory:

```bash
cd /var/www/html
```

Now, create a new file named `custom_404.html` using the `nano` text editor:

```bash
sudo nano custom_404.html
```

Copy and paste the following HTML code into the editor. This simple page displays a friendly, styled message to the user:

```html
<!DOCTYPE html>
<html>
  <head>
    <title>Page Not Found</title>
    <style>
      body {
        font-family: Arial, sans-serif;
        text-align: center;
        padding: 50px;
      }
      h1 {
        color: #e74c3c;
      }
    </style>
  </head>
  <body>
    <h1>Oops! Page Not Found</h1>
    <p>We could not find the page you were looking for.</p>
    <p>Please check the URL or go back to the homepage.</p>
  </body>
</html>
```

To save the file in `nano`:

1. Press `Ctrl + O`, then `Enter` to confirm.
2. Press `Ctrl + X` to exit.

Verify that the file was created successfully:

```bash
ls -l custom_404.html
```

*This step is checked by the lab.*

## 3. Configure Nginx to Use the Custom Page

Now that we have our "sign" (the HTML file), we need to tell Nginx when to use it. We do this by editing the main server configuration file.

Open the default configuration file with `nano`:

```bash
sudo nano /etc/nginx/sites-enabled/default
```

We need to add two blocks of code inside the `server { ... }` block. A good place to insert them is right before the `location / { ... }` block.

Add the following lines:

```nginx
    error_page 404 /custom_404.html;

    location = /custom_404.html {
        root /var/www/html;
        internal;
    }
```

**Breaking down the configuration:**

1. `error_page 404 /custom_404.html;`: This tells Nginx, "If a 404 error happens, internally redirect the request to `/custom_404.html`."
2. `location = /custom_404.html { ... }`: This tells Nginx where to find that specific file.
3. `internal;`: This is a security measure. It prevents users from accessing the error page directly (e.g., by typing `http://yoursite.com/custom_404.html`). They only see it if there is an actual error.

The word `internal` is important because it shows that Nginx can make internal routing decisions that are different from what users may request directly.

Save the file (`Ctrl + O`, `Enter`) and exit (`Ctrl + X`).

Before we restart the server, let's check for any typos:

```bash
sudo nginx -t
```

If the test is successful, reload Nginx to apply the new rules:

```bash
sudo service nginx reload
```

*This step is checked by the lab.*

## 4. Trigger a 404 Error

Now it's time to test our work. We will intentionally try to access a page that doesn't exist to see how the server responds.

First, let's confirm the site works normally by checking the headers of the homepage:

```bash
curl -I http://localhost/
```

You should see `HTTP/1.1 200 OK`. The `-I` flag tells curl to fetch only the headers (the status code), not the page content.

Now, try to access a page that definitely doesn't exist, like `/missing_page`:

```bash
curl -I http://localhost/missing_page
```

You should see `HTTP/1.1 404 Not Found`.

That confirms the server is keeping the correct HTTP semantics. A custom error page should still report the correct error status unless you deliberately want different behavior.

This confirms that Nginx correctly identifies that the page is missing. In the next step, we will check if it's sending the *correct content* along with that error code.

*This step is checked by the lab.*

## 5. Verify the Response Content

Finally, let's verify that the user actually sees your nice HTML page instead of the ugly default one.

Run the `curl` command again, but this time **without** the `-I` flag so we can see the actual HTML code:

```bash
curl http://localhost/this-page-does-not-exist
```

Look at the output. You should see the HTML code from your `custom_404.html` file:

```html
<!DOCTYPE html>
<html>
<head>
    <title>Page Not Found</title>
...
    <h1>Oops! Page Not Found</h1>
...
</html>
```

If you see "Oops! Page Not Found", congratulations! You have successfully replaced the default error message with your own custom design.

*This step is checked by the lab.*

## 6. Summary

In this lab, you configured Nginx to provide a better user experience during errors. You learned how to:

1. **Design** a custom HTML error page.
2. **Configure** the `error_page` directive in the Nginx server block.
3. **Protect** the error page from direct access using `internal`.
4. **Verify** the configuration using `curl`.

Custom error pages are a simple but professional touch that makes any web server implementation robust and user-friendly.

