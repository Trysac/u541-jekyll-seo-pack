# Build the plugin from a Liquid tag, a generator and a post-render hook

Status: accepted (generated, pending human review)

## Context

Page metadata, a sitemap and a build audit must be written from the front matter, deterministically, and the audit must be able to fail the build.

## Decision

Use a Liquid tag for the head elements, a Jekyll generator for sitemap.xml and a :site, :post_render hook for the audit. Logic lives in pure functions (Support, Head, StructuredData, Audit.problems) that take plain hashes, and JSON-LD is escaped so it cannot close a script element. Only the standard library and Jekyll are used.

## Consequences

The units can be tested without a site, and integration specs build real sites. The audit sees the front matter and excerpts of pages and posts only, not other collections. No timestamp is written, so builds are reproducible.
