# Project record

## Objective

Jekyll plugin that writes page metadata, canonical links, sitemap and structured data, and warns about missing or repeated ones. A static site loses visits because of repeated titles, missing descriptions and a sitemap that nobody updates; the plugin writes these parts from the front matter and lists the problems on each build.

## Scope

- In scope: the public API documented in [README.md](../README.md): the Liquid tag `seo_pack`, the generator `Trysac::JekyllSeoPack::Sitemap`, and `Trysac::JekyllSeoPack::Audit`.
- Out of scope: sending the sitemap to search engines, analytics, translations and image creation.

## Timeline

| Date | Event                                                 |
| ---- | ----------------------------------------------------- |
| 2026 | Repository created from the factory utility template. |

## Effort metrics

Measured values only; a value that has not been measured stays "pending measurement".

| Metric                  | Value               |
| ----------------------- | ------------------- |
| Tokens (input / output) | 558251 / 73838      |
| Hours (human)           | pending measurement |
| Cost (USD)              | 0.6909              |
