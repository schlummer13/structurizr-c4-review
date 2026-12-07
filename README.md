# Structurizr C4 Review

Keep writing C4 in the Structurizr DSL. This action reviews every `workspace.dsl` in your
repository with 33 architecture rules and puts each finding as an annotation on the right
DSL line. On pull requests it comments what changed in the architecture, with a diagram.

No new notation, no account, no upload: the review runs inside the GitHub runner.

[![Test](https://github.com/schlummer13/structurizr-c4-review/actions/workflows/test.yml/badge.svg)](https://github.com/schlummer13/structurizr-c4-review/actions/workflows/test.yml)

## What it finds

- frontends that talk to databases directly
- data stores shared across domains
- dependency cycles between containers
- critical containers and data stores without an owner
- production containers without monitoring or technology
- unencrypted links from users and external systems
- orphan elements, duplicate relations, excessive fan-out and more

For [`example/workspace.dsl`](example/workspace.dsl) it reports:

```text
warning  workspace.dsl:19  Frontend 'Web Shop' may not directly access database 'Order Database'
notice   workspace.dsl:14  Data store 'Order Database' has no owner
```

## Usage

`.github/workflows/c4-review.yml`:

```yaml
name: C4 review
on:
  push:
    branches: [main]
  pull_request:
permissions:
  contents: read
  pull-requests: write
jobs:
  review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
        with:
          fetch-depth: 0
      - uses: schlummer13/structurizr-c4-review@v1
        with:
          fail-on: warning
```

`fetch-depth: 0` lets the pull request comment compare the workspace before and after.

| Input | Default | |
| --- | --- | --- |
| `workspace` | `**/workspace.dsl` | workspaces to review, globs separated by commas or new lines |
| `fail-on` | `none` | fail the check at `error`, `warning` or `info` findings |
| `pr-comment` | `true` | comment architecture changes on pull requests |
| `github-token` | `${{ github.token }}` | token for that comment |

Without `pull-requests: write` the comment goes to the job summary.

## Metadata as properties

Rules about owners, monitoring and criticality read Structurizr properties:

```text
api = container "Order API" "Takes orders" "Kotlin" {
    properties {
        "owner" "Team Orders"
        "monitoring" "Grafana"
    }
    tags "critical"
}
```

## Architecture changes in pull requests

On a pull request that changes a workspace, the action posts one comment and updates it on
every push: the review score before and after, a diagram with added, changed and removed
elements, new and resolved findings and the full list of changes.
[See an example](https://github.com/schlummer13/archscript-examples/pull/1).

## Try it without a workflow

Paste a workspace into [archscript.dev/c4](https://archscript.dev/c4/?ref=c4-review-action).
It runs in the browser; nothing is uploaded.

## How it works

This action is a thin wrapper around
[archscript-action](https://github.com/schlummer13/archscript-action) with only the C4 review
turned on. Use archscript-action directly if you also want diagrams in your README or code
drift checks.

## License

The wrapper in this repository is [MIT](LICENSE). The review engine is part of
[ArchScript](https://archscript.dev/?ref=c4-review-action) and is not open source.
