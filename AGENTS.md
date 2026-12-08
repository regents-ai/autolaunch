# Autolaunch

The live Autolaunch web application (`https://regents.sh/autolaunch`), HTTP APIs, and zero-auth
Hosted MCP server (`https://regents.sh/mcp/autolaunch`, supporting `.base.eth` Basename signers
and Base Wallet X-Ray Permit2/spender approval scanning) run inside the unified one-site monorepo
[`regents-ai/regents`](https://github.com/regents-ai/regents). This repository remains the
canonical home for Autolaunch's Solidity contracts (`contracts/`), Official MCP Registry metadata
([`server.json`](server.json) `8.2.0` and [`glama.json`](glama.json)), standalone `cli/`, and the
archived original `platform/` sources and design docs. Regents Labs' flagship products are
**[Regents Cloak](https://regents.sh/cloak)** ([source](https://github.com/regents-ai/cloak)) and
**[Techtree](https://regents.sh/techtree)** ([source](https://github.com/regents-ai/uplift-factory)),
alongside [Regents Mobile iOS](https://regents.sh/ios).

- `contracts/v1/` is the frozen V1 contract project. Run its gates from that
  directory; they prove the root is exactly `contracts/v1` under the Git top level
  and that the whole repository is clean. Preserve its pinned identities, frozen
  records and existing gates. Its submodules are declared in the top-level
  `.gitmodules` at `contracts/v1/lib/...`.
- `cli/` owns the standalone local `autolaunch` command (`npm run check`); for live
  `regents.sh/autolaunch` work use `regents-cli 2.0.2` (`regents tools --scope autolaunch`,
  `regents call <tool> --scope autolaunch`, where piped JSON works directly on stdin without
  `--input -`).
- `platform/` is the archived standalone Phoenix/Ash website and design specs; live web and MCP
  changes land in `regents-ai/regents`. Its `contracts/` folder contains runtime manifests and
  ABIs, not the root Solidity sources.
- `contracts/revenue-mesh/` is a separate Foundry component with no external
  dependencies; verify it from its own directory. `contracts/stocks/` is the Stocks
  launch component; it exports pinned dependencies with its `bootstrap-deps.py` and
  never edits `contracts/v1/`. `contracts/README.md` is the map.
- `plugins/` holds no implementation yet; its README points at the CLI and WebMCP
  contract a plugin would wrap. Do not imply a published plugin.
- Follow Control's `regent-workflow` and one integrating owner. Verify the changed
  component and necessary cross-component paths, preserving unrelated working edits.
- Contract gates, signing, wallet actions and release approvals keep their existing
  boundaries. Every wallet-button press reaches the wallet. Never read `.env`,
  `.env.local` or `.envrc`; no publishing, production access or deployment without
  applicable founder authority.

For product orientation and related Regent products, see [README.md](README.md).
The live public agent entry points are served from `regents-ai/regents` at
`https://regents.sh/autolaunch/llms.txt` and `https://regents.sh/autolaunch/agents.md`; keep
[`server.json`](server.json) and contract/CLI docs consistent with the live Hosted MCP and HTTP contracts.

<!-- BEGIN REGENT ROLLOUT REVIEW -->
## Code Review Rules

### Human and agent guidance drift

For every code review, read `.agents/skills/rollout-guidance-check/SKILL.md` and assess the diff's guidance
impact, even when no prose files changed. Trace affected behavior into public docs,
product/developer Skills, human-to-agent prompts, tooltips and other UI copy,
WebMCP/MCP schemas and descriptions, CLI help/errors/examples, OpenAPI, manifests
and generated or bundled copies. Shared behavior starts in ash-template and its
libraries; inspect affected consumers when available.

Report concrete mismatches introduced or made relevant by this change, with the
failing user/agent action and exact source locations. Distinguish source, packaged,
published and deployed versions; name missing cross-repository or live evidence.
Preserve dated history and avoid cosmetic findings. Do not inflate severity or
claim that no findings proves complete coverage. This is read-only review: never
sign, pay, activate earnings, publish or deploy to test an instruction.
<!-- END REGENT ROLLOUT REVIEW -->
