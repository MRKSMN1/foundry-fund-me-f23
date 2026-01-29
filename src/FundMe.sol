// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {PriceConverter} from "./PriceConverter.sol";
import {AggregatorV3Interface} from "./interfaces/AggregatorV3Interface.sol";

// Custom errors are cheaper than strings and keep revert reasons explicit.
error FundMe__NotOwner();

contract FundMe {
    // Library usage keeps conversion logic out of this contract and reusable.
    using PriceConverter for uint256;

    // Constant is uppercase to signal "never changes" and to save gas.
    uint256 public constant MINIMUM_USD = 5e18;

    // Public array provides a free getter for learning/testing visibility.
    address[] private s_funders;
    // Public mapping gives a free getter to inspect contribution totals.
    mapping(address => uint256) private s_addressToAmountFunded;

    // i_ prefix marks an immutable set once in the constructor.
    address private immutable i_owner;
    // s_ prefix marks private storage; we expose it only via functions.
    AggregatorV3Interface private s_priceFeed;

    // Constructor injection makes the price feed swappable per network.
    constructor(address priceFeed) {
        i_owner = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);
    }

    // Payable function so users can send ETH and be tracked.
    function fund() public payable {
        // Require enforces minimum funding amount in USD terms.
        require(
            msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD,
            "Didn't send enough ETH"
        );
        s_funders.push(msg.sender);
        s_addressToAmountFunded[msg.sender] += msg.value;
    }

    function cheaperWithdraw() public onlyOwner {
        uint256 fundersLength = s_funders.length;
        for (
            uint256 funderIndex = 0;
            funderIndex < fundersLength;
            funderIndex++
        ) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;
        }
        s_funders = new address[](0);
        (bool success, ) = payable(msg.sender).call{
            value: address(this).balance
        }("");
        require(success, "Call failed");
    }

    // Withdraw is restricted to the owner to protect pooled funds.
    function withdraw() public onlyOwner {
        for (
            uint256 funderIndex = 0;
            funderIndex < s_funders.length;
            funderIndex++
        ) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;
        }

        s_funders = new address[](0);

        (bool success, ) = payable(msg.sender).call{
            value: address(this).balance
        }("");
        require(success, "Call failed");
    }

    // View function exposes a dependency value for tests and UIs.
    function getVersion() public view returns (uint256) {
        return s_priceFeed.version();
    }

    // Modifier centralizes access control for clarity and reuse.
    modifier onlyOwner() {
        if (msg.sender != i_owner) revert FundMe__NotOwner();
        _;
    }

    // receive/fallback route direct ETH transfers into fund logic.
    receive() external payable {
        fund();
    }

    // Fallback handles unknown calls that still send ETH.
    fallback() external payable {
        fund();
    }

    // Getter functions for private state variables.
    function getAddressToAmountFunded(
        address fundingAddress
    ) external view returns (uint256) {
        return s_addressToAmountFunded[fundingAddress];
    }

    function getFunder(uint256 index) external view returns (address) {
        return s_funders[index];
    }

    function getOwner() external view returns (address) {
        return i_owner;
    }
}
