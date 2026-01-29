// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// Library holds pure/view helpers to keep the main contract focused on state.
// The import path is local so it stays stable across tooling setups.
import {AggregatorV3Interface} from "./interfaces/AggregatorV3Interface.sol";
library PriceConverter {
    // Internal helper: only contracts using this library can call it.
    function getPrice(
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        (, int256 price, , , ) = priceFeed.latestRoundData();
        // Convert Chainlink's 8 decimals to 18 for consistent math.
        return uint256(price) * 1e10;
    }

    // Converts ETH amount to USD using the injected price feed.
    function getConversionRate(
        uint256 ethAmount,
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        uint256 ethPrice = getPrice(priceFeed);
        uint256 ethAmountInUsd = (ethPrice * ethAmount) / 1e18;
        return ethAmountInUsd;
    }
}
