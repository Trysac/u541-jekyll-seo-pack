# Declare bigdecimal and require Jekyll 4.4

Status: accepted

## Context

Ruby 4 no longer ships `base64`, `csv` and `bigdecimal` as default gems. Jekyll 4.3 requires the first two without declaring them, and Liquid 4.0.4, which every Jekyll 4 uses, requires `bigdecimal` without declaring it. A site on Ruby 4 fails to load Jekyll unless those gems are in its bundle.

## Decision

Require Jekyll `>= 4.4, < 5`, which declares `base64` and `csv`, and add `bigdecimal` (`>= 3.1, < 5`) as a runtime dependency of this gem. This supersedes the "only the standard library and Jekyll" part of ADR 0002.

## Consequences

The gem loads on Ruby 4 with no change in the user's `Gemfile`, and the specs run against the real gems. The `bigdecimal` line can go when Liquid declares it. Sites pinned to Jekyll 4.3 must upgrade first.
