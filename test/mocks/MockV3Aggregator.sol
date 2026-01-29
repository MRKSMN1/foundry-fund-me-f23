// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title MockV3Aggregator
 * @notice Mock version of Chainlink AggregatorV3Interface
 * @notice Used for local testing when you don't want real Chainlink oracles
 */
contract MockV3Aggregator {
    // Public variables expose a free getter for tests.
    uint8 public decimals;
    // Public answer lets tests read the current mocked price.
    int256 public answer;
    // Constant version matches Chainlink and is fixed at compile time.
    uint256 public constant version = 4;

    // Constructor sets initial mock state for deterministic tests.
    constructor(uint8 _decimals, int256 _initialAnswer) {
        decimals = _decimals;
        answer = _initialAnswer;
    }

    // View function mirrors Chainlink interface for compatibility.
    function latestRoundData()
        public
        view
        returns (
            uint80 roundId,
            int256 _answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        return (0, answer, 0, 0, 0);
    }

    // Public setter is acceptable in mocks to simulate price updates.
    function updateAnswer(int256 _answer) public {
        answer = _answer;
    }
}
