// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.26;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {StocksBindings} from "../src/StocksBindings.sol";
import {AerodromeStockRouteV2} from "../src/routes/AerodromeStockRouteV2.sol";

/// @title DeployStockRoutesBase
/// @notice Deploys the Base Memestake stock routes for CRCLc and INTCc from the pinned deployer
///         at nonces 81 and 82 (two plain zero-value contract creations, and nothing else).
/// @dev Every check runs while Foundry simulates the script, before any broadcast signs anything:
///      chain id must be Base (8453), deployer live nonce must equal the pinned starting nonce,
///      each created route must land at its predicted CREATE address, its immutable bindings and
///      Chainlink review quote must succeed, and the deployer's nonce must advance by exactly 2.
///      Admission onto StocksLaunchpadV3 (0x1db36b3BD9eC61c54B06a753FeC0b425237D7E7C) is a
///      separate Governance Safe batch signed only after both routes have landed.
contract DeployStockRoutesBase is Script {
    uint256 internal constant BASE_CHAIN_ID = 8453;
    address internal constant DEPLOYER = 0x9b2C414614aEE294202c1219520955EF3B596031;
    uint256 internal constant STARTING_NONCE = 81;

    // CRCLc — Circle Internet Group Inc. (Base)
    address internal constant CRCLC_STOCK = 0xB20000000000000000000019f6E7C675b73C2e4D;
    address internal constant CRCLC_POOL = 0x294666AD6a415E8C33Af801225c04079BB4f1133;
    address internal constant CRCLC_FEED = 0x0231cF2635D1E17bB5c2462cc7504Ba1fBd61f33;
    address internal constant CRCLC_ROUTE = 0x40ACF3Ce73585b770Cfd1af5Cd0f029f8DE88A00;

    // INTCc — Intel Corporation (Base)
    address internal constant INTCC_STOCK = 0xB2000000000000000000004AFF16039bA04bdFBc;
    address internal constant INTCC_POOL = 0x3D384288fA79B51De882B06B617aB7989CcAd4f3;
    address internal constant INTCC_FEED = 0xAB657C39bac0D5886250D70849e2E3E008F2EECB;
    address internal constant INTCC_ROUTE = 0x25feA1D6Df39165085b0dE63544BCb8C63F0CFa0;

    error WrongChain(uint256 expected, uint256 found);
    error DeployerNonceMismatch(uint256 expected, uint256 found);
    error PredictionMismatch(string symbol, address expected, address found);
    error CreationAddressMismatch(string symbol, address expected, address found);
    error BindingMismatch(string symbol, string field, address expected, address found);
    error ZeroQuote(string symbol);
    error DeployerNonceNotAdvancedExactly(uint256 expected, uint256 found);

    function run() external returns (address crclcRoute, address intccRoute) {
        if (block.chainid != BASE_CHAIN_ID) revert WrongChain(BASE_CHAIN_ID, block.chainid);

        address expectedCrclc = vm.computeCreateAddress(DEPLOYER, STARTING_NONCE);
        address expectedIntcc = vm.computeCreateAddress(DEPLOYER, STARTING_NONCE + 1);
        if (expectedCrclc != CRCLC_ROUTE) revert PredictionMismatch("CRCLc", CRCLC_ROUTE, expectedCrclc);
        if (expectedIntcc != INTCC_ROUTE) revert PredictionMismatch("INTCc", INTCC_ROUTE, expectedIntcc);

        uint256 nonceBefore = vm.getNonce(DEPLOYER);
        if (nonceBefore != STARTING_NONCE) revert DeployerNonceMismatch(STARTING_NONCE, nonceBefore);

        vm.startBroadcast(DEPLOYER);
        crclcRoute = address(new AerodromeStockRouteV2(CRCLC_STOCK, CRCLC_POOL, CRCLC_FEED));
        intccRoute = address(new AerodromeStockRouteV2(INTCC_STOCK, INTCC_POOL, INTCC_FEED));
        vm.stopBroadcast();

        if (crclcRoute != CRCLC_ROUTE) revert CreationAddressMismatch("CRCLc", CRCLC_ROUTE, crclcRoute);
        if (intccRoute != INTCC_ROUTE) revert CreationAddressMismatch("INTCc", INTCC_ROUTE, intccRoute);

        _verifyRoute("CRCLc", AerodromeStockRouteV2(crclcRoute), CRCLC_STOCK, CRCLC_POOL, CRCLC_FEED);
        _verifyRoute("INTCc", AerodromeStockRouteV2(intccRoute), INTCC_STOCK, INTCC_POOL, INTCC_FEED);

        uint256 nonceAfter = vm.getNonce(DEPLOYER);
        if (nonceAfter != STARTING_NONCE + 2) {
            revert DeployerNonceNotAdvancedExactly(STARTING_NONCE + 2, nonceAfter);
        }

        console2.log("AerodromeStockRouteV2 CRCLc", crclcRoute);
        console2.log("AerodromeStockRouteV2 INTCc", intccRoute);
    }

    function _verifyRoute(
        string memory symbol,
        AerodromeStockRouteV2 route,
        address expectedStock,
        address expectedPool,
        address expectedFeed
    ) internal view {
        if (route.stock() != expectedStock) {
            revert BindingMismatch(symbol, "stock", expectedStock, route.stock());
        }
        if (route.usdc() != StocksBindings.USDC) {
            revert BindingMismatch(symbol, "usdc", StocksBindings.USDC, route.usdc());
        }
        if (address(route.pool()) != expectedPool) {
            revert BindingMismatch(symbol, "pool", expectedPool, address(route.pool()));
        }
        if (address(route.feed()) != expectedFeed) {
            revert BindingMismatch(symbol, "feed", expectedFeed, address(route.feed()));
        }
        if (route.quoteExactIn(StocksBindings.USDC, expectedStock, 100e6) == 0) revert ZeroQuote(symbol);
    }
}
