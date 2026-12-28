# Architecture

The gem `u541-jekyll-seo-pack` (module `Trysac::JekyllSeoPack`, required as `trysac/jekyll_seo_pack`) is a Jekyll plugin made of small parts.

| Part | Role |
|---|---|
| `Support` | Pure helpers: HTML escaping, description cutting, absolute URLs, script-safe JSON. |
| `StructuredData` | Builds the schema.org hash (`BlogPosting` or `WebPage`). |
| `Head` | Builds the HTML of the page head from site configuration and page data. |
| `Tag` | The Liquid tag `seo_pack`; it calls `Head`. |
| `Sitemap` | A generator that adds `sitemap.xml`; entries are sorted by URL. |
| `Audit` | Finds repeated titles and missing descriptions; a `:site, :post_render` hook runs it and, with `seo_pack: {strict: true}`, raises `Error` (code `strict_violation`). |
| `Error` | Base error with a stable `code`. |

Output contains no clock value and every list is sorted, so two builds give identical bytes. JSON-LD is written with `<`, `>`, `&` and line separators as unicode escapes, so no text can close the script element. Text given to `Support.plain_text` is limited to 1,000,000 bytes.
