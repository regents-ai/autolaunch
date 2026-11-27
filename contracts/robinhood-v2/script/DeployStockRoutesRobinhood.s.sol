// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.26;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {UniswapV3StockRouteV1} from "../src/routes/UniswapV3StockRouteV1.sol";
import {UniswapV4StockRouteV1} from "../src/routes/UniswapV4StockRouteV1.sol";

/// @title DeployStockRoutesRobinhood
/// @notice Deploys the five Robinhood Chain Memestake stock routes (GLD on Uniswap v3, and COIN,
///         CRWV, ORCL, NBIS on hookless Uniswap v4 pools) from the pinned deployer at nonces 62..66
///         (five plain zero-value contract creations, and nothing else).
/// @dev Every check runs while Foundry simulates the script, before any broadcast signs anything:
///      chain id must be Robinhood Chain (4663), deployer live nonce must equal 62, each created
///      route must land at its predicted CREATE address, its immutable bindings, exact v4 poolId
///      and Chainlink review quote must succeed, and the deployer's nonce must advance by exactly 5.
///      Admission onto RobinhoodStocksLaunchpadV2 (0xc0e910234d2a057Eb5E78B69C5149567617c0563) is a
///      separate Admin Safe batch signed only after all five routes have landed.
contract DeployStockRoutesRobinhood is Script {
    uint256 internal constant ROBINHOOD_CHAIN_ID = 4663;
    address internal constant DEPLOYER = 0x9b2C414614aEE294202c1219520955EF3B596031;
    uint256 internal constant STARTING_NONCE = 62;

    address internal constant USDG = 0x5fc5360D0400a0Fd4f2af552ADD042D716F1d168;
    address internal constant POOL_MANAGER = 0x8366a39CC670B4001A1121B8F6A443A643e40951;

    // Nonce 62: GLD — SPDR Gold Trust • Robinhood Token (Uniswap v3)
    address internal constant GLD_STOCK = 0xC9a981FEE1F9DEc688bb123ccDeCc63D0deBFC4e;
    address internal constant GLD_POOL = 0x7A6A053eCCf1446A2633E05aA6D40D09381997ec;
    address internal constant GLD_FEED = 0x470A51258068043bd43dC0a56245625C9fE86eB0;
    address internal constant GLD_ROUTE = 0x3a53A08F75D48146d67B55970144Ce723F8c9EEc;

    // Nonce 63: COIN — Coinbase • Robinhood Token (Uniswap v4, hookless, fee=10000, tickSpacing=200)
    address internal constant COIN_STOCK = 0x6330D8C3178a418788dF01a47479c0ce7CCF450b;
    uint24 internal constant COIN_FEE = 10_000;
    int24 internal constant COIN_TICK_SPACING = 200;
    bytes32 internal constant COIN_POOL_ID = 0x007a13fa152f6dc383cad20a8eaab4e1e2538b606936eae2a424f8aa47d6db31;
    address internal constant COIN_FEED = 0xA3a468A452940B7D6b69991207B508c609a98Ef2;
    address internal constant COIN_ROUTE = 0x291806CeE99eeB97f04202BFc3891e71b57fE0eB;

    // Nonce 64: CRWV — CoreWeave • Robinhood Token (Uniswap v4, hookless, fee=9000, tickSpacing=90)
    address internal constant CRWV_STOCK = 0x5f10A1C971B69e47e059e1dC91901B59b3fB49C3;
    uint24 internal constant CRWV_FEE = 9_000;
    int24 internal constant CRWV_TICK_SPACING = 90;
    bytes32 internal constant CRWV_POOL_ID = 0x237014478f7ef98afbe7412ac35b6a3f96b8fb111de48b7c4dbf49dba4bd9c4b;
    address internal constant CRWV_FEED = 0xe1b3aABCAFAd1c94708dc1367dcfF8Aa4407487C;
    address internal constant CRWV_ROUTE = 0x59212a5974e2411D2060BEa2c7141763E7E979B0;

    // Nonce 65: ORCL — Oracle • Robinhood Token (Uniswap v4, hookless, fee=10000, tickSpacing=200)
    address internal constant ORCL_STOCK = 0xb0992820E760d836549ba69BC7598b4af75dEE03;
    uint24 internal constant ORCL_FEE = 10_000;
    int24 internal constant ORCL_TICK_SPACING = 200;
    bytes32 internal constant ORCL_POOL_ID = 0xc2ce4784e1e72cf0221b51b30c8aaadf6c0b12863cf03ab3687854fb7b1d850a;
    address internal constant ORCL_FEED = 0x0e6a64a2B58A6693a531E6c555f3A5d042eEA844;
    address internal constant ORCL_ROUTE = 0xD01303C1D55A49C25c424Ac8fd6039f1c63E3a05;

    // Nonce 66: NBIS — Nebius Group • Robinhood Token (Uniswap v4, hookless, fee=9900, tickSpacing=99)
    address internal constant NBIS_STOCK = 0x9D9c6684F596F66a64C030B93A886D51Fd4D7931;
    uint24 internal constant NBIS_FEE = 9_900;
    int24 internal constant NBIS_TICK_SPACING = 99;
    bytes32 internal constant NBIS_POOL_ID = 0x7c2f9ce1214ba9baf56d1b6a1fc640c1b63e9a711172c0c7d10e5a9c4a3d4f0c;
    address internal constant NBIS_FEED = 0xE1D87B116Ba0fe898998f1D140339D1fA1E09705;
    address internal constant NBIS_ROUTE = 0x810B5D80248ccF976DE916EAd952D8E594116891;

    error WrongChain(uint256 expected, uint256 found);
    error DeployerNonceMismatch(uint256 expected, uint256 found);
    error PredictionMismatch(string symbol, address expected, address found);
    error CreationAddressMismatch(string symbol, address expected, address found);
    error BindingMismatch(string symbol, string field, address expected, address found);
    error PoolIdMismatch(string symbol, bytes32 expected, bytes32 found);
    error ZeroQuote(string symbol);
    error DeployerNonceNotAdvancedExactly(uint256 expected, uint256 found);

    function run()
        external
        returns (address gldRoute, address coinRoute, address crwvRoute, address orclRoute, address nbisRoute)
    {
        if (block.chainid != ROBINHOOD_CHAIN_ID) {
            revert WrongChain(ROBINHOOD_CHAIN_ID, block.chainid);
        }

        _checkPrediction("GLD", 0, GLD_ROUTE);
        _checkPrediction("COIN", 1, COIN_ROUTE);
        _checkPrediction("CRWV", 2, CRWV_ROUTE);
        _checkPrediction("ORCL", 3, ORCL_ROUTE);
        _checkPrediction("NBIS", 4, NBIS_ROUTE);

        uint256 nonceBefore = vm.getNonce(DEPLOYER);
        if (nonceBefore != STARTING_NONCE) revert DeployerNonceMismatch(STARTING_NONCE, nonceBefore);

        vm.startBroadcast(DEPLOYER);
        gldRoute = address(new UniswapV3StockRouteV1(USDG, GLD_STOCK, GLD_POOL, GLD_FEED));
        coinRoute =
            address(new UniswapV4StockRouteV1(USDG, COIN_STOCK, POOL_MANAGER, COIN_FEE, COIN_TICK_SPACING, COIN_FEED));
        crwvRoute =
            address(new UniswapV4StockRouteV1(USDG, CRWV_STOCK, POOL_MANAGER, CRWV_FEE, CRWV_TICK_SPACING, CRWV_FEED));
        orclRoute =
            address(new UniswapV4StockRouteV1(USDG, ORCL_STOCK, POOL_MANAGER, ORCL_FEE, ORCL_TICK_SPACING, ORCL_FEED));
        nbisRoute =
            address(new UniswapV4StockRouteV1(USDG, NBIS_STOCK, POOL_MANAGER, NBIS_FEE, NBIS_TICK_SPACING, NBIS_FEED));
        vm.stopBroadcast();

        if (gldRoute != GLD_ROUTE) revert CreationAddressMismatch("GLD", GLD_ROUTE, gldRoute);
        if (coinRoute != COIN_ROUTE) revert CreationAddressMismatch("COIN", COIN_ROUTE, coinRoute);
        if (crwvRoute != CRWV_ROUTE) revert CreationAddressMismatch("CRWV", CRWV_ROUTE, crwvRoute);
        if (orclRoute != ORCL_ROUTE) revert CreationAddressMismatch("ORCL", ORCL_ROUTE, orclRoute);
        if (nbisRoute != NBIS_ROUTE) revert CreationAddressMismatch("NBIS", NBIS_ROUTE, nbisRoute);

        _verifyV3("GLD", UniswapV3StockRouteV1(gldRoute), GLD_STOCK, GLD_POOL, GLD_FEED);
        _verifyV4("COIN", UniswapV4StockRouteV1(coinRoute), COIN_STOCK, COIN_POOL_ID, COIN_FEED);
        _verifyV4("CRWV", UniswapV4StockRouteV1(crwvRoute), CRWV_STOCK, CRWV_POOL_ID, CRWV_FEED);
        _verifyV4("ORCL", UniswapV4StockRouteV1(orclRoute), ORCL_STOCK, ORCL_POOL_ID, ORCL_FEED);
        _verifyV4("NBIS", UniswapV4StockRouteV1(nbisRoute), NBIS_STOCK, NBIS_POOL_ID, NBIS_FEED);

        uint256 nonceAfter = vm.getNonce(DEPLOYER);
        if (nonceAfter != STARTING_NONCE + 5) {
            revert DeployerNonceNotAdvancedExactly(STARTING_NONCE + 5, nonceAfter);
        }

        console2.log("UniswapV3StockRouteV1 GLD ", gldRoute);
        console2.log("UniswapV4StockRouteV1 COIN", coinRoute);
        console2.log("UniswapV4StockRouteV1 CRWV", crwvRoute);
        console2.log("UniswapV4StockRouteV1 ORCL", orclRoute);
        console2.log("UniswapV4StockRouteV1 NBIS", nbisRoute);
    }

    function _checkPrediction(string memory symbol, uint256 offset, address expected) internal pure {
        address found = vm.computeCreateAddress(DEPLOYER, STARTING_NONCE + offset);
        if (found != expected) revert PredictionMismatch(symbol, expected, found);
    }

    function _verifyV3(
        string memory symbol,
        UniswapV3StockRouteV1 route,
        address expectedStock,
        address expectedPool,
        address expectedFeed
    ) internal view {
        if (route.stock() != expectedStock) {
            revert BindingMismatch(symbol, "stock", expectedStock, route.stock());
        }
        if (route.usdg() != USDG) revert BindingMismatch(symbol, "usdg", USDG, route.usdg());
        if (address(route.pool()) != expectedPool) {
            revert BindingMismatch(symbol, "pool", expectedPool, address(route.pool()));
        }
        if (address(route.feed()) != expectedFeed) {
            revert BindingMismatch(symbol, "feed", expectedFeed, address(route.feed()));
        }
        if (route.quoteExactIn(USDG, expectedStock, 100e6) == 0) revert ZeroQuote(symbol);
    }

    function _verifyV4(
        string memory symbol,
        UniswapV4StockRouteV1 route,
        address expectedStock,
        bytes32 expectedPoolId,
        address expectedFeed
    ) internal view {
        if (route.stock() != expectedStock) {
            revert BindingMismatch(symbol, "stock", expectedStock, route.stock());
        }
        if (route.usdg() != USDG) revert BindingMismatch(symbol, "usdg", USDG, route.usdg());
        if (address(route.poolManager()) != POOL_MANAGER) {
            revert BindingMismatch(symbol, "poolManager", POOL_MANAGER, address(route.poolManager()));
        }
        if (address(route.feed()) != expectedFeed) {
            revert BindingMismatch(symbol, "feed", expectedFeed, address(route.feed()));
        }
        if (route.poolId() != expectedPoolId) revert PoolIdMismatch(symbol, expectedPoolId, route.poolId());
        if (route.quoteExactIn(USDG, expectedStock, 100e6) == 0) revert ZeroQuote(symbol);
    }
}
