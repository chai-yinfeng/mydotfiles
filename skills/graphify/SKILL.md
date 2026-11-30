---
name: graphify
description: Query or build a Graphify code graph for a project. Use when the user asks for Graphify or when an existing graphify-out/graph.json can answer a question about code relationships, architecture, or dependencies.
---

# Graphify

Run from the target project root. Use `uvx --isolated --from graphifyy==0.9.104 graphify` for every CLI call. This uses an isolated uv environment and does not require installing a global tool. If `uvx` is unavailable or cannot resolve the package, report the failure.

## Query an existing graph

Check for `graphify-out/graph.json` and reuse it without rebuilding. For a graph stored elsewhere, pass its path with `--graph`.

```sh
uvx --isolated --from graphifyy==0.9.104 graphify query 'How does the cache work?' --budget 1200
uvx --isolated --from graphifyy==0.9.104 graphify explain 'Cache'
uvx --isolated --from graphifyy==0.9.104 graphify path 'Cache' 'Storage'
```

Confirm important findings in the referenced source files. For ambiguous names, use the reported candidates to refine the query. A missing or outdated graph does not block ordinary code searches.

## Build or refresh a graph

Build or update only when the user requests it. For a local code-only build, run:

```sh
GRAPHIFY_BACKEND=none uvx --isolated --from graphifyy==0.9.104 graphify extract . --code-only
```

Check that `graphify-out/graph.json` was written and report any missing inputs. For document or media extraction, use the [upstream guide](https://docs.graphify.com/) to select a backend with the user before sending project content to a provider. Keep using the isolated CLI invocation.
