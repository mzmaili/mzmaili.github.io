# zmaili.net

Repo for the site [zmaili.net](https://zmaili.net)

## Security on GitHub Pages

GitHub Pages does not apply `_headers`. Every HTML document therefore sets a
Content Security Policy and referrer policy before loading resources. The CSP
allows the site's Google Analytics, font, and icon providers without allowing
inline scripts. Redirect-only pages do not need scripts.

Only `https://zmaili.net` loads the standard GA4 tag. When the browser allows
analytics cookies, GA4 can recognize returning browsers. Local previews never
load the tag.

HTML cannot set `frame-ancestors`, `X-Frame-Options`, `X-Content-Type-Options`,
`Permissions-Policy`, or HSTS. GitHub controls the actual response headers.
`_headers` is a reference for a header-capable host, not evidence that these
protections are active. If adding a proxy, test the CSP in report-only mode
there before enforcing it, and verify headers on the public URL.
