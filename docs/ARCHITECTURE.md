# Architecture

## Purpose

The gem `u541-jekyll-seo-pack` is a small, dependency-free Ruby library: Jekyll plugin that writes page metadata, canonical links, sitemap and structured data, and warns about missing or repeated ones

## Shape

```text
caller code --> require "trysac/jekyll_seo_pack" (lib/trysac/jekyll_seo_pack.rb)
                    |
                    +-- module Trysac::JekyllSeoPack (lib/trysac/jekyll_seo_pack/)
                          +-- modules with pure module functions; no I/O, no global mutable state
                          +-- @api private helpers (optional)
```

- **Public API**: every public module, class, constant and method under `lib/` that is not marked
  `@api private`. Private helpers may change without a major version.
- **Errors**: invalid input raises an `ArgumentError` subclass of the library (such as
  `BlankInputError`) documented with `@raise`. The library never prints, exits, monkey-patches
  core classes or changes global state.
- **Side effects**: none. If a feature needs I/O, accept an IO object, a string or a small duck
  type instead of opening files, and record the choice in an ADR.

## Quality contract

`scripts/check.rb` is the single definition of the gates; `fabrica.json` tells the factory and CI
how to run it. See [TESTING.md](TESTING.md).

## Decisions

Architecture decisions are recorded in [decisions/](decisions/) as numbered ADRs.
