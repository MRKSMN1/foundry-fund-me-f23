// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

// Helper configs keep network-specific addresses in one place.
// This avoids hardcoding values across contracts and tests.
contract PracticeHelperConfig is Script {
    uint8 private constant DECIMALS = 8;
    int256 private constant INITIAL_PRICE = 2000e8;
    // Struct groups related config so scripts can return one value.
    struct NetworkConfig {
        address priceFeed;
    }

    // Public so scripts can read the chosen config without extra getters.
    NetworkConfig public activeNetworkConfig;

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaConfig();
        } else {
            activeNetworkConfig = getLocalConfig();
        }
    }

    function getSepoliaConfig() public pure returns (NetworkConfig memory) {
        // TODO: replace address(0) with the Sepolia ETH/USD feed.
        address sepoliaEthUsdPriceFeed = 0x694AA1769357215DE4FAC081bf1f309aDC325306;
        return NetworkConfig(sepoliaEthUsdPriceFeed);
    }

    function getLocalConfig() public returns (NetworkConfig memory) {
        // vm.startBroadcast() would be used here if deploying a mock.
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(
            DECIMALS,
            INITIAL_PRICE
        );
        vm.stopBroadcast();
        return NetworkConfig(address(mockPriceFeed));
    }

    function getActiveNetworkConfig()
        public
        view
        returns (NetworkConfig memory)
    {
        return activeNetworkConfig;
    }
}
