// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

// Helper configs gather network-specific addresses in one place.
// This keeps deployment logic clean and avoids scattered hardcoding.
contract HelperConfig is Script {
    // Public struct gives a simple getter so scripts can read config easily.
    NetworkConfig public activeNetworkConfig;

    // Struct groups related config to keep constructor returns tidy.
    struct NetworkConfig {
        address sepoliaEthUsdPriceFeed;
    }

    // Constants use uppercase to signal "fixed at compile time".
    // Private keeps them internal so only this config contract uses them.
    uint8 private constant DECIMALS = 8;
    int256 private constant INITIAL_PRICE = 2000e8;

    // Constructor chooses a config based on chain id (network-specific).
    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthUsdPriceFeed();
        } else {
            activeNetworkConfig = getAnvilEthUsdPriceFeed();
        }
    }

    // Pure because it returns a hardcoded address and touches no state.
    function getSepoliaEthUsdPriceFeed()
        public
        pure
        returns (NetworkConfig memory)
    {
        NetworkConfig memory sepoliaConfig = NetworkConfig(
            0x694AA1769357215DE4FAC081bf1f309aDC325306
        );
        return sepoliaConfig;
    }

    // Local configs often deploy mocks so tests do not depend on live RPCs.
    function getAnvilEthUsdPriceFeed() public returns (NetworkConfig memory) {
        // If already set, reuse it to avoid redeploying mocks.
        if (activeNetworkConfig.sepoliaEthUsdPriceFeed != address(0)) {
            return activeNetworkConfig;
        }

        // vm.startBroadcast() is required to create contracts on-chain.
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(
            DECIMALS,
            INITIAL_PRICE
        );
        vm.stopBroadcast();

        NetworkConfig memory anvilConfig = NetworkConfig(
            address(mockPriceFeed)
        );
        return anvilConfig;
    }
}
