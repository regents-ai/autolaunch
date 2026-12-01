# Regents Autolaunch

**Onchain stock offerings, tokenized US equity trading & cross-chain spreads, Covered Calls, Isolated After-Hours Exposure, Multi-Protocol Earn, and fair-price Uniswap CCA launches on Base (`8453`) and Robinhood Chain (`4663`).**

Autolaunch is built by [Regents Labs](https://regents.sh) (`@regents_sh`). Every onchain action is **100% non-custodial** — prepared unsigned (with Regents' ERC-8021 Builder Code appended) and signed directly in the user's own wallet. Public market reads, live quotes, spreads, and feeds require no account or API key.

[Live App](https://regents.sh/autolaunch/app) · [Overview](https://regents.sh/autolaunch) · [Developer Docs](https://regents.sh/docs/autolaunch) · [Agent & MCP Guide](https://regents.sh/docs/autolaunch/agents) · [OpenAPI 3.1](https://regents.sh/autolaunch/openapi.json) · [Published ABIs](https://regents.sh/autolaunch/contracts/abi) · [How the Contracts Work](contracts/README.md)

---

## Live AiFi & Onchain Stock Products

| Product | Networks | Live Surface | What it does |
| --- | --- | --- | --- |
| **Trade & Cross-Chain Spreads** | Base (`8453`) & Robinhood Chain (`4663`) | [`/autolaunch/trade`](https://regents.sh/autolaunch/trade) | Aggregates live single-block `Multicall3` quotes across Base DEXs (Uniswap V3, Aerodrome Slipstream CL, Slipstream MetaDEX, Aerodrome V2) and Robinhood 24/7 tokenized stocks (`USDG ↔ STOCK` + 2-hop rotations), plus an equal-notional Base ↔ Robinhood Spreads Leaderboard and ERC-8021 unsigned swap preparation. |
| **Multi-Protocol Earn** | Base & Robinhood Chain | [`/autolaunch/earn`](https://regents.sh/autolaunch/earn) | Ranks live onchain yields and available withdrawal liquidity across Base (Aave V3 USDC/WETH/EURC/cbBTC, Morpho ERC-4626 Gauntlet/Steakhouse/Clearstar/Moonwell vaults, Spark Savings sUSDC, Compound III Comet USDC) and Robinhood Chain (Morpho ERC-4626 Steakhouse/Yearn/Galaxy USDG vaults). **0% protocol fee** from Autolaunch. |
| **Onchain Covered Calls** | Base (`8453`) | [`/autolaunch/stock/covered-call`](https://regents.sh/autolaunch/stock/covered-call) | Non-custodial weekly European-style covered calls on Base tokenized US stocks via `CoveredCallsV2` (Friday 21:00 UTC expiries, 24h post-expiry exercise window, standing escrowed USDC bids with instant `sell_to_bid`, fixed 1% premium fee). |
| **Isolated After-Hours Exposure** | Base (`8453`) | [`/autolaunch/stock/isolated-afters`](https://regents.sh/autolaunch/stock/isolated-afters) | Splits a Base stock token for a fixed term into fully collateralized **After-Hours** (`16:00 ET → 09:30 ET`) and **Market-Hours** (`09:30 ET → 16:00 ET`) exposure tokens settled on Chainlink rounds with bounded knock-out and zero margin calls. |
| **Onchain Stocks Directory** | Base & Robinhood Chain | [`/autolaunch/stocks`](https://regents.sh/autolaunch/stocks) | Verified catalog of Base and Robinhood tokenized US equities & ETFs with issuer identity, contract addresses, Chainlink oracle feeds, dated DEX pool evidence, cross-chain siblings, and direct trade/launch links. |
| **Memestock Auctions** | Base & Robinhood Chain | [`/autolaunch/auctions`](https://regents.sh/autolaunch/auctions) | Fair-price Uniswap Continuous Clearing Auctions (CCA) pairing a memecoin with an admitted tokenized stock (`1B` supply: `49.75%` auction, `49.75%` permanently locked Uniswap v4 LP, `0.5%` 30-day creator vest). |
| **Revstake Auctions** | Base (`8453`) | [`/autolaunch/auctions`](https://regents.sh/autolaunch/auctions) | Fair-price Uniswap CCA auctions priced in `$REGENT` for AI agents and x402 services routing stablecoin revenue to stakers (`100B` supply: `20%` auction, up to `10%` permanently locked Uniswap v4 LP, `70%` 1-year treasury vest). |

---

## Hosted MCP (`/mcp/autolaunch`), CLI (`regents-cli`), & Keyless Live Feeds

Autolaunch exposes **49 tools** on a dedicated scoped Streamable HTTP MCP server (`POST https://regents.sh/mcp/autolaunch`) covering Base & Robinhood tokenized stocks, multi-venue DEX quotes & spreads, Covered Calls (`covered_call_book`, `covered_call_quote`, `covered_call_positions`, `prepare_covered_call`), Multi-Protocol Earn (`earn_products`, `earn_quote`, `earn_positions`, `prepare_earn`), Isolated After-Hours, CCA auctions, and ERC-8021 unsigned transaction preparation.

### Connect Claude Code, Codex, or MCP clients

```bash
# Claude Code (scoped Autolaunch MCP server, 49 tools)
claude mcp add --transport http autolaunch https://regents.sh/mcp/autolaunch

# Codex CLI
codex mcp add autolaunch --url https://regents.sh/mcp/autolaunch

# Install unified regents-cli (PyPI: regents-cli)
uv tool install --python 3.14 'regents-cli[browser,mcp]'
regents auth login --site regents

# Pair your agent with a one-time code from https://regents.sh/account/agents
regents protocol agents pair --json < ~/pair.json
```

### CLI quick examples (`regents autolaunch`)

```bash
# Search paginated Base & Robinhood tokenized stocks
regents autolaunch stocks list --chain base --availability available --limit 25 --json

# Live Base <-> Robinhood cross-chain stock spreads & swap quote
regents autolaunch trade spreads --symbols NVDA,AAPL,TSLA --amount 100 --json
regents autolaunch trade quote --chain base --sell USDC --buy NVDAc --amount 100 --json

# Live Base Covered Calls & Multi-Protocol Earn vaults
regents autolaunch covered-calls book AMZNc --json
regents autolaunch earn list --json

# Conditional AiFi strategy planner & recurring automation playbooks
regents autolaunch strategies plan --goal optimize_yield --amount 100 --json
regents autolaunch automations list --json
```

### Keyless real-time feeds & machine contracts

- **Live SSE stream:** `GET https://regents.sh/api/v1/autolaunch/stream` (`topics=spreads,earn,auctions,covered_calls`, `min_spread_bps`, `once=true`, `Last-Event-ID`)
- **RSS 2.0 feed:** [https://regents.sh/autolaunch/feed.xml](https://regents.sh/autolaunch/feed.xml)
- **JSON Feed 1.1:** [https://regents.sh/api/v1/autolaunch/feed.json](https://regents.sh/api/v1/autolaunch/feed.json)
- **MCP Server Card:** [https://regents.sh/mcp/autolaunch/server-card](https://regents.sh/mcp/autolaunch/server-card)
- **Capabilities manifest:** [https://regents.sh/autolaunch/capabilities.json](https://regents.sh/autolaunch/capabilities.json)
- **OpenAPI 3.1 contract:** [https://regents.sh/autolaunch/openapi.json](https://regents.sh/autolaunch/openapi.json)
- **Published contract ABIs (15 JSONs):** [https://regents.sh/autolaunch/contracts/abi](https://regents.sh/autolaunch/contracts/abi)
- **Agent discovery:** [`llms.txt`](https://regents.sh/autolaunch/llms.txt) · [`agents.md`](https://regents.sh/autolaunch/agents.md) · [`skill.md`](https://regents.sh/autolaunch/skill.md)

---

## CCA Auctions, Fee Splits & Staking

Every Autolaunch launch runs through Uniswap's **Continuous Clearing Auction (CCA)** so every bid above clearing pays the same single clearing price per block (no early snipers or MEV bundling). If an auction fails to reach its fixed floor minimum, the Uniswap CCA contract refunds **100% of every bid** automatically.

| Launch | Hook fee (on top of `0.30%` LP fee) | Destinations |
| --- | --- | --- |
| **Revstake (Base v3)** | `3.0%` | `2.0%` token staking splitter · `1.0%` `$REGENT` staking (or Regent Safe if collected in launch token) |
| **Memestock (Base v3)** | `4.3%` of gross stock side | `3.0%` token staking splitter · `1.0%` converted to USDC for `$REGENT` staking · `0.3%` creator in stock |
| **Memestock (Robinhood v2)** | `4.3%` of gross stock side | `3.0%` token staking splitter · `1.0%` USDG held in protocol inbox until bridged · `0.3%` creator in stock |

Locked Uniswap v4 liquidity cannot be withdrawn — only fees can be collected into the token's staking contract (`98%` to stakers, `2%` to Regent).

---

## Security & Custody Boundaries

- **Non-custodial by design:** Autolaunch never holds user keys or funds. Every swap, Earn deposit/withdraw, Covered Call action, After-Hours split, bid, launch, and stake is returned as unsigned calldata (with **ERC-8021 Builder Codes** appended on Trade & Earn) for explicit wallet signing.
- **Immutable contracts:** Deployed launchpads, hooks, LP lockers, splitters, and `CoveredCallsV2` contracts are non-upgradeable.
- **Public source & ABIs:** All Solidity contracts live under [`contracts/`](contracts/README.md) with deployment records (`contracts/revstake-v3`, `contracts/stocks-v3`, `contracts/robinhood-v2`, `contracts/covered-calls-v2`) and live JSON ABIs at [`https://regents.sh/autolaunch/contracts/abi`](https://regents.sh/autolaunch/contracts/abi).
- **Risk disclosure:** Onchain trading, options, yield vaults, and newly launched tokens involve smart-contract, oracle, market, and issuer risk. No return is guaranteed. No external firm audit has been completed; contracts were analyzed with Trail of Bits / Crytic tooling and tested against live Base and Robinhood Chain state.

---

## Repository Structure & Topics

- [`contracts/`](contracts/README.md) — Foundry Solidity contracts, deployment manifests, and ceremony runbooks (`revstake-v3`, `stocks-v3`, `robinhood-v2`, `covered-calls-v2`, `exposure`).
- Platform web, API, LiveView UI, and Hosted MCP server are unified inside [`regents-ai/regents`](https://github.com/regents-ai/regents) and served live at [`https://regents.sh/autolaunch`](https://regents.sh/autolaunch).
- CLI client lives in [`regents-ai/regents-cli`](https://github.com/regents-ai/regents-cli) (PyPI: [`regents-cli`](https://pypi.org/project/regents-cli/)).

**Topics:** `base` `robinhood-chain` `uniswap-v4` `cca` `tokenized-stocks` `covered-calls` `defi` `mcp` `ai-agents` `erc-8021`

## License

MIT. See [LICENSE](LICENSE). Libraries under `contracts/v1/lib/` and `contracts/stocks/lib/` retain their respective licenses.
