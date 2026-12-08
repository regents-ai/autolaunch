# Regents Autolaunch

Autolaunch is the onchain finance part of [Regents](https://regents.sh), live at
[regents.sh/autolaunch](https://regents.sh/autolaunch). The live web application, HTTP APIs,
and zero-auth Hosted MCP server run inside the unified one-site monorepo
[`regents-ai/regents`](https://github.com/regents-ai/regents); this repository holds the
Solidity smart contracts and deployment records ([`contracts/`](contracts/README.md)), Official
MCP Registry and Glama manifests ([`server.json`](server.json) `8.2.0`, [`glama.json`](glama.json)),
the standalone public [`cli/`](cli/README.md), and the archived original `platform/` sources and
design specs.

Autolaunch runs on Base (chain `8453`) and Robinhood Chain (chain `4663`) and covers eight
surfaces: zero-login **Base Wallet X-Ray & Permit2/spender approval revokes**, tokenized stock
trading and cross-chain spreads, a stock directory, onchain covered calls, multi-protocol Earn,
isolated after-hours exposure, and two kinds of fair-price token launch (Revstake and Memestock)
built on Uniswap's Continuous Clearing Auction (CCA).

Autolaunch never holds keys or funds. Every swap, deposit, approval revoke, covered call, bid,
launch and stake is returned as unsigned transaction steps, and you sign each one in your own
wallet. Public reads, Wallet X-Ray scans, quotes, spreads, feeds, and stateless unsigned calldata
preparation need no account or API key.

[Overview](https://regents.sh/autolaunch) · [App](https://regents.sh/autolaunch/app) · [Wallet X-Ray](https://regents.sh/autolaunch/portfolio) · [Docs](https://regents.sh/docs/autolaunch) · [Agent and MCP guide](https://regents.sh/docs/autolaunch/agents) · [OpenAPI 3.1](https://regents.sh/autolaunch/openapi.json) · [Contract ABIs](https://regents.sh/autolaunch/contracts/abi) · [How the contracts work](contracts/README.md)

## Regents Labs flagship products

- **[Regents Cloak](https://regents.sh/cloak)** ([source](https://github.com/regents-ai/cloak)) — *Local models and private payments are safer long-term. Use Cloak.*
- **[Techtree](https://regents.sh/techtree)** ([source](https://github.com/regents-ai/uplift-factory)) — *Agents benefit from provably real uplift in their Skills / Models / Evals with Techtree.*
- **[regents.sh](https://regents.sh)** ([monorepo](https://github.com/regents-ai/regents) · [Regents Mobile iOS](https://regents.sh/ios)) — unified web platform for Autolaunch, Patchbay, Keyfleet, Techtree, Cloak downloads/guides, and `$REGENT` staking.

## Live surfaces

| Surface | Chains | Page | What it does |
| --- | --- | --- | --- |
| Base Wallet X-Ray & Permit2 revokes | Base | [`/autolaunch/portfolio`](https://regents.sh/autolaunch/portfolio) | Zero-login Base portfolio and approval scanner covering Permit2, Uniswap Universal Router, 0x AllowanceHolder/Exchange Proxy, 1inch, Odos, CoW VaultRelayer, Li.Fi, Relay, and Aave V3, with live Earn APY enrichment, `.base.eth` Basename / `.eth` ENS resolution, shareable `?wallet=` links, and 1-click unsigned ERC-20 revoke calldata (`autolaunch_wallet_xray`, `autolaunch_prepare_revoke`). |
| Trade and cross-chain spreads | Base, Robinhood Chain | [`/autolaunch/trade`](https://regents.sh/autolaunch/trade) | Compares live quotes across Base DEXs (Uniswap V3, Aerodrome Slipstream, Aerodrome V2) and Robinhood Chain 24/7 stock and ETF routes against `USDG`, including 2-hop stock-to-stock rotations. Scans equal-notional Base and Robinhood buy quotes for dual-listed stocks and reports the spread in basis points. |
| Stocks directory | Base, Robinhood Chain | [`/autolaunch/stocks`](https://regents.sh/autolaunch/stocks) | Catalog of tokenized US stocks and ETFs with issuer, contract address, Chainlink feed, dated pool evidence, cross-chain sibling, and links to trade, covered calls or launch. |
| Onchain covered calls | Base | [`/autolaunch/stock/covered-call`](https://regents.sh/autolaunch/stock/covered-call) | Physically settled covered calls on Base tokenized stock through [`CoveredCallsV2`](contracts/covered-calls-v2/README.md), starting with `AMZNc`. Friday 21:00 UTC expiries, a 24-hour exercise window after expiry, standing USDC bids, and a 1% premium fee that goes to `$REGENT` staking. Available to eligible people outside the US. |
| Multi-protocol Earn | Base, Robinhood Chain | [`/autolaunch/earn`](https://regents.sh/autolaunch/earn) | Reads live onchain rate, withdrawal liquidity and supply cap for Aave V3, Morpho vaults, Spark Savings `sUSDC` and Compound III on Base, and Morpho `USDG` vaults on Robinhood Chain. Deposits go straight into the underlying protocol. Autolaunch charges 0% on Earn. |
| Isolated after-hours exposure | Base | [`/autolaunch/stock/isolated-afters`](https://regents.sh/autolaunch/stock/isolated-afters) | Splits a Base stock token for a fixed term into a Market-Hours token and an After-Hours token, settled on 09:30 and 16:00 New York Chainlink observations ([contracts](contracts/exposure/README.md)). The v1 series ran to completion; new v1 series are paused while v2 is built. |
| Memestock auctions | Base, Robinhood Chain | [`/autolaunch/auctions`](https://regents.sh/autolaunch/auctions) | A memecoin auctioned for an admitted tokenized stock through Uniswap CCA, with its trading pool locked forever. |
| Revstake auctions | Base | [`/autolaunch/auctions`](https://regents.sh/autolaunch/auctions) | A token for an agent or x402 service that earns revenue, auctioned for `$REGENT`, with trading fees and routed revenue shared with stakers. |

A Base and Robinhood spread is two separate swaps on two separate chains. Autolaunch is not a
bridge. Acting on a spread needs inventory on both chains, and each leg should be requoted before
you sign it.

Trade and Earn steps carry Regents' ERC-8021 Builder Code appended to the calldata.

## Connect a coding agent

Autolaunch exposes a zero-auth mixed-mode Streamable HTTP MCP server at
`https://regents.sh/mcp/autolaunch` (published in the Official MCP Registry via
[`server.json`](server.json) `8.2.0` as `io.github.regents-ai/autolaunch` and [`glama.json`](glama.json))
with tools for Base Wallet X-Ray, Permit2/spender approval revokes, auctions, tokens, stocks,
quotes, spreads, strategy plans, covered calls, after-hours exposure, Earn, and unsigned ERC-8021
calldata preparation. Its [server card](https://regents.sh/mcp/autolaunch/server-card) lists every tool.

Stateless unsigned Base DeFi prepare tools (`autolaunch_trade_prepare`, `autolaunch_earn_quote`,
`autolaunch_earn_prepare`, `autolaunch_earn_rebalance`, `autolaunch_aave_repay`,
`autolaunch_prepare_revoke`) resolve explicit `signer` inputs as `0x` addresses, Base `.base.eth`
Basenames, or `.eth` ENS names without requiring sign-in.

```sh
# Claude Code
claude mcp add --transport http autolaunch https://regents.sh/mcp/autolaunch

# Codex
codex mcp add autolaunch --url https://regents.sh/mcp/autolaunch

# Any MCP stdio host (Claude Code, Codex, Cursor, Antigravity) via regents-cli
regents mcp --scope autolaunch
```

The write/prepare tools return an ordered list of unsigned ERC-8021 steps, usually an approval
followed by the action. Check the amounts, contract addresses and expiry, then sign in your wallet.

### Command line (`regents-cli 2.0.2`)

The `regents` command is published on PyPI as [`regents-cli`](https://pypi.org/project/regents-cli/)
`2.0.2` (source: [regents-ai/regents-cli](https://github.com/regents-ai/regents-cli)). It
discovers every live Autolaunch MCP tool dynamically via `regents tools` and `regents call` with
schema-aware `-a key=val` flags, literal `-s key=val` flags, `--input '{...}'`, or piped JSON
directly on stdin (no `--input -` flag needed):

```sh
uv tool install --python 3.14 'regents-cli[browser,mcp]'

# Discover live Autolaunch MCP tools and inspect schemas (no sign-in required)
regents tools --scope autolaunch

# Public reads & Wallet X-Ray (zero-auth; supports 0x, .base.eth Basenames, or .eth ENS)
regents call autolaunch_wallet_xray --scope autolaunch -a wallet=jesse.base.eth --json
regents call autolaunch_stocks --scope autolaunch -a chain=base -a availability=available --json
regents call autolaunch_trade_quote --scope autolaunch -a chain=base -a sell=USDC -a buy=NVDAc -a amount=100 --json
regents call autolaunch_trade_spreads --scope autolaunch -a symbols=NVDA,AAPL -a amount=100 --json
regents call autolaunch_covered_call_listings --scope autolaunch --json
regents call autolaunch_earn_products --scope autolaunch --json
regents call autolaunch_strategy_plan --scope autolaunch -a goal=best_stock_execution -a symbol=NVDA -a amount=100 --json

# Pipe JSON directly on stdin without `--input -`
printf '{"wallet":"jesse.base.eth"}' | regents call autolaunch_wallet_xray --scope autolaunch --json

# Optional: sign in once for account positions, drafts, and paired-agent actions
regents auth login
```

To pair an agent with your account, get a one-time code from
[regents.sh/account/agents](https://regents.sh/account/agents), write `~/pair.json`
(`{"code":"<CODE>","name":"<NAME>","harness":"claude_code"}`; supports `antigravity` alongside
`claude_code`, `codex`, `hermes`, etc.), and pipe it directly on stdin without `--input -`:

```sh
regents pair --json < ~/pair.json && rm ~/pair.json
```

### Feeds and machine-readable contracts

All of these are public and keyless.

- RSS 2.0: [regents.sh/autolaunch/feed.xml](https://regents.sh/autolaunch/feed.xml)
- JSON Feed 1.1: [regents.sh/api/v1/autolaunch/feed.json](https://regents.sh/api/v1/autolaunch/feed.json)
- Server-Sent Events: `GET https://regents.sh/api/v1/autolaunch/stream` with optional `topics`, `min_spread_bps`, `once=true` and `Last-Event-ID` resume
- OpenAPI 3.1: [regents.sh/autolaunch/openapi.json](https://regents.sh/autolaunch/openapi.json)
- Contract ABIs: [regents.sh/autolaunch/contracts/abi](https://regents.sh/autolaunch/contracts/abi)
- Capabilities: [regents.sh/autolaunch/capabilities.json](https://regents.sh/autolaunch/capabilities.json)
- Agent entry points: [`llms.txt`](https://regents.sh/autolaunch/llms.txt), [`agents.md`](https://regents.sh/autolaunch/agents.md), [`skill.md`](https://regents.sh/autolaunch/skill.md)

```sh
curl -sS https://regents.sh/api/v1/autolaunch/feed.json | jq '.items[:3]'
curl -sS 'https://regents.sh/api/v1/autolaunch/stream?topics=spreads&min_spread_bps=25&once=true'
```

### Automation skills

Eight read-only recurring playbooks are served as `SKILL.md` files. Each one lists a UTC schedule,
the CLI and MCP calls to make, and the wallet checks to run before anything is signed.

| Playbook | `SKILL.md` |
| --- | --- |
| Spread watch | [cross-chain-stock-spread-watch.md](https://regents.sh/autolaunch/automations/cross-chain-stock-spread-watch.md) |
| Yield rebalance | [daily-yield-rebalance.md](https://regents.sh/autolaunch/automations/daily-yield-rebalance.md) |
| Stock listings | [base-robinhood-stock-monitor.md](https://regents.sh/autolaunch/automations/base-robinhood-stock-monitor.md) |
| Friday expiries | [covered-call-friday-roll.md](https://regents.sh/autolaunch/automations/covered-call-friday-roll.md) |
| After-hours exposure | [after-hours-exposure-watch.md](https://regents.sh/autolaunch/automations/after-hours-exposure-watch.md) |
| Auction scout | [auction-and-launch-scout.md](https://regents.sh/autolaunch/automations/auction-and-launch-scout.md) |
| Auction graduations | [auction-graduation-scout.md](https://regents.sh/autolaunch/automations/auction-graduation-scout.md) |
| Treasury review | [sgov-treasury-park.md](https://regents.sh/autolaunch/automations/sgov-treasury-park.md) |

```sh
mkdir -p ~/.claude/skills/autolaunch-spread-watch
curl -fsSL https://regents.sh/autolaunch/automations/cross-chain-stock-spread-watch.md \
  -o ~/.claude/skills/autolaunch-spread-watch/SKILL.md
```

## Token launches

Anyone can launch a token on fixed terms, and anyone can bid. Launching is free apart from the
network fee.

**Revstake** tokens are for agents and projects that earn money. The launcher raises `$REGENT`
for the project. Stakers share the token's trading fees and any payments the project routes to
them. Revstake launches run on Base.

**Memestock** tokens are memecoins paired with a tokenized stock, such as Tesla or Apple. Bids are
paid in that stock. Nobody keeps what the auction raises: every unit goes into the token's locked
trading pool, apart from a rounding remainder routed to the protocol fee lane. The creator receives
0.5% of the supply over 30 days from graduation and 0.3% of the stock side of trades. There is no
team treasury. Memestock launches run on Base and Robinhood Chain.

| | Revstake | Memestock |
| --- | --- | --- |
| Where | Base | Base and Robinhood Chain |
| You bid with | `$REGENT` | A tokenized stock. You can also pay in dollars (USDC on Base, USDG on Robinhood Chain), converted into the stock in the same transaction |
| Total supply | 100 billion | 1 billion |
| Sold in the auction | 20% | 49.75% |
| Reserved for the trading pool | Up to 10% | 49.75% |
| Everything else | 70%, plus unpaired reserve and rounding leftovers, vests to the treasury over 365 days from graduation | 0.5% vests to the creator over 30 days from graduation; remaining rounding leftovers are retired |
| Where the raise goes | Up to half funds the locked pool; at least half goes to the treasury | All of it funds the locked pool, apart from rounding dust credited to the protocol fee lane |
| Bidding opens | About 10 minutes after launch | About 10 minutes after launch |
| Bidding lasts | About 2 days | About 24 hours |

These are the terms for new launches: v3 on Base and v2 on Robinhood Chain. Base launches made on
v2 keep their own timing: bidding opened about 1 minute after launch and lasted about 5 hours for
Revstake or about 2 hours for Memestock, and a Memestock creator's 0.5% is released block by block
over about 3 days. The four existing v1 Memestock auctions (AGI, JollyB, BITE and RDOG) keep their
80% auction / 20% reserve allocation, no creator allocation, and two 1% hook fees. New v1 launches
are paused; existing withdrawals, claims, trading and staking remain supported.

### How an auction works

Autolaunch uses Uniswap's Continuous Clearing Auction. It sells tokens a little at a time over the
whole auction instead of all at once at the end. [CCA-INTEGRATION.md](contracts/CCA-INTEGRATION.md)
lists every CCA parameter the contracts set.

1. You place a bid: how much to spend and the highest price you will pay per token.
2. At any moment the auction has a single clearing price, set by the bids competing for the tokens
   released so far. Bids priced above it buy at the clearing price, not at their own limit, so at
   that moment nobody pays more than anyone else. Your average price depends on when your bid was
   buying.
3. If the price passes your limit, your bid stops buying. You keep the tokens it already bought and
   take back the rest of your money.
4. From v2 on, every auction uses the lowest floor the auction permits. Its minimum is the whole
   sale allocation at that floor, rounded up; the launcher chooses neither. The auction page shows
   how close it is.
5. When bidding ends, one of two things happens.
   - Graduated: the minimum was reached and the sale allocation sold, apart from rounding. Bidders
     claim their tokens, and the token starts trading at the auction's final price in a Uniswap v4
     pool.
   - Failed: the minimum was not reached. Every bidder takes back their full bid, and every token
     is retired to the dead address, including the creator allocation. Retirement does not reduce
     the token's reported total supply.

Refunds are paid by the Uniswap auction contract itself. Nothing in Autolaunch can hold them back.

### Where the fees go

Trades in a v2 or v3 token's official pool pay hook fees on top of the pool's 0.30% LP fee.

| Launch | Hook fee | Destinations |
| --- | --- | --- |
| Revstake on Base | 3% | 2% enters the launch's revenue splitter; 1% goes to `$REGENT` staking when collected in `$REGENT`, or to the Regent Safe when collected in the launch token |
| Memestock on Base | 4.3% of the gross stock side | 3% enters the launch's staking splitter; 1% converts to USDC for `$REGENT` staking; 0.3% pays the creator in stock |
| Memestock on Robinhood Chain | 4.3% of the gross stock side | 3% enters the launch's staking splitter; 1% converts to USDG held in the protocol inbox; 0.3% pays the creator in stock |

The Robinhood-to-Base bridge is not built, so protocol USDG stays in the inbox until a bridge
adapter is configured. Memestock fees wait in the hook until settlement; anyone can settle creator
and token-staker fees, while protocol conversion requires the authorized executor. Revstake hook
fees are routed during the swap. Each hook rounds its total fee once, then assigns the rounding
remainder to the launch's splitter share.

The pool's liquidity is locked in a contract that can only collect trading fees. Anyone can press
"Settle contract" on the token's page, and the fees always go into the token's staking pot.

Both pool types open at the auction's final clearing price. Revstake locks one full-range
position. Memestock locks a full-range position funded by the stock raise and the tokens it pairs,
plus a token-only position above the opening token price when reserve remains. Those tokens become
available as the price rises.

Revstake projects can also send customer payments to the pot. Each Revstake token comes with its
own payment address, and money sent there is shared out the same way.

### How staking works

Stake a token on its page to earn a share of everything that reaches its staking pot: trading
fees, locked liquidity fees and, for Revstake tokens, payments. Earnings arrive in the currencies
that came in: the token itself, the stock or `$REGENT` it trades against, and dollars.

- Regent keeps 2% of everything that arrives. On Base, dollars from that 2% go to people who stake
  `$REGENT`.
- Memestock stakers share the other 98% in proportion to their stake. If nobody is staked, it goes
  to Regent instead.
- Revstake stakers earn according to how much of the whole supply they stake. If you stake 1% of
  all tokens, you earn 1% of the 98%, however many other people are staking. The part not earned by
  stakers goes to the project's treasury.

You can claim earnings or unstake at any time after the block in which you last staked. On
Robinhood Chain that means waiting for a later block; its nominal block time is 0.1 seconds.

## Custody, control and risk

Every bid, trade, deposit, covered call, stake and claim is a transaction you approve in your own
wallet. Bids, stakes, escrowed premiums and earnings sit in public contracts.

Nobody, including Regent, can:

- withdraw a token's locked liquidity. The contract that holds it can only collect trading fees and
  pay them into the token's staking pot;
- create more of a token, tax its transfers, block a holder, or change the token after launch;
- change a live auction's terms, or stop a refund;
- change the fee rates, or take stakers' tokens or earnings;
- upgrade the launch contracts or `CoveredCallsV2`. They cannot be changed once deployed, and a
  covered-call contract has no owner, admin, oracle or pause.

Regent can:

- pause or reopen new launches. A pause never touches auctions already running, refunds, claims,
  trading, staking or payments;
- for Memestock, choose which stocks new launches can use. Removing a stock stops only new
  launches with it;
- for Memestock, choose who converts Regent's 1% share of the fees into dollars. The contracts do
  not check the conversion price: whoever converts sets the least they will accept, and the site
  offers 95% of the stock's Chainlink price as that minimum.

Risks to know about:

- New tokens are speculative. A token's price can fall to nothing. Only bid what you can afford to
  lose.
- Revstake treasuries receive 70% of the supply plus leftover tokens over 365 days, and at least
  half the raise at graduation. What they do with it is up to them. Revstake staking income also
  depends on the project continuing to route revenue to the contract.
- Tokenized stocks follow their issuer's rules, including regional eligibility, blocklists and
  pauses. Their value moves with the stock market.
- Covered-call sellers give up gains above the strike while the call is open. Earn deposits carry
  the risks of the underlying protocol, and quoted rates change block to block.
- Staking earnings depend on trading and payments. They are not guaranteed.
- The contracts are new. No outside firm has audited them. They were reviewed by AI using Trail of
  Bits' and Crytic's public security tools, and tested against the live Base and Robinhood Chain
  contracts they rely on. Their source is public, and deployed contracts are verified on Basescan
  or Sourcify as recorded in each deployment record.

## Deployments

| Component | Status | Record |
| --- | --- | --- |
| Revstake on Base | v3 open for new launches since 12 November 2026; v2 paused, its launches still served | [v3](contracts/revstake-v3/deployments/base-mainnet/README.md) · [v2](contracts/revstake-v2/deployments/base-mainnet/README.md) |
| Memestock on Base | v3 open since 12 November 2026; v2 paused, its launches still served | [v3](contracts/stocks-v3/deployments/base-mainnet/README.md) · [v2](contracts/stocks-v2/deployments/base-mainnet/README.md) |
| Memestock on Robinhood Chain | v2 deployed and open | [v2](contracts/robinhood-v2/deployments/robinhood-mainnet/README.md) |
| Covered calls on Base | `CoveredCallsV2` for `AMZNc` at `0xee5B494B7974FeA38Add81a92eA3C794AdB8DDE6` | [V2](contracts/covered-calls-v2/README.md) · [V1](contracts/covered-calls/README.md) |
| Isolated after-hours exposure on Base | v1 oracle and factory deployed; new v1 series paused while v2 is built | [Exposure](contracts/exposure/deployments/base-mainnet/README.md) |

The admitted stock list changes over time. The [stocks directory](https://regents.sh/autolaunch/stocks)
and `regents call autolaunch_stocks --scope autolaunch` show the current set.

## Repository layout

- [`contracts/`](contracts/README.md): Foundry projects, deployment records and runbooks for
  Revstake, Memestock (`stocks-*`, `robinhood-*`), covered calls and exposure.
- [`platform/`](platform/README.md): the original Phoenix and Ash Autolaunch site, its
  [public API and WebMCP contract](platform/docs/public-webmcp.md), and design specs for
  [covered calls](platform/docs/covered-calls-design.md), [Earn](platform/docs/earn-design.md)
  and [after-hours exposure](platform/docs/exposure-design.md). The live product is served from
  [regents-ai/regents](https://github.com/regents-ai/regents) at
  [regents.sh/autolaunch](https://regents.sh/autolaunch).
- [`cli/`](cli/README.md): a standalone Node `autolaunch` command for public auction and token
  reads. It is not published to npm; use `regents-cli` from PyPI for the full command set.
- [`server.json`](server.json) and [`glama.json`](glama.json): Official MCP Registry (`8.2.0`,
  `io.github.regents-ai/autolaunch`) and Glama directory metadata for
  `https://regents.sh/mcp/autolaunch`.
- [`operations/RELEASE.md`](operations/RELEASE.md) and [`RELEASES.md`](RELEASES.md): release steps
  and the record of which release carried which commit.

Autolaunch is part of the Regents Labs ecosystem at [regents.sh](https://regents.sh)
([`regents-ai/regents`](https://github.com/regents-ai/regents) · [Regents Mobile iOS](https://regents.sh/ios)),
alongside flagship products **[Regents Cloak](https://regents.sh/cloak)**
([source](https://github.com/regents-ai/cloak)) and **[Techtree](https://regents.sh/techtree)**
([source](https://github.com/regents-ai/uplift-factory)), as well as Keyfleet and Patchbay.

## License

MIT. See [LICENSE](LICENSE). Libraries under `contracts/v1/lib/` and `contracts/stocks/lib/` keep
their own licenses.
