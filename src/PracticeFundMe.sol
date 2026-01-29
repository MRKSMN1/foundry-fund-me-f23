// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {AggregatorV3Interface} from "./interfaces/AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConverter.sol";

error PracticeFundMe__NotOwner();

// This contract is intentionally incomplete for learning purposes.
// It focuses on structure, naming, and where logic would live.

contract PracticeFundMe {
    using PriceConverter for uint256;
    // Public constant explains a protocol-level rule and is readable in tests.
    AggregatorV3Interface private s_priceFeed;
    uint256 public constant MINIMUM_USD = 5e18;

    // i_ prefix signals an immutable value set once in the constructor.
    // Private keeps it internal; getters expose only what we choose.
    address public immutable i_owner;

    // Public mapping provides a free getter for tests and UIs.
    mapping(address => uint256) public addressToAmountFunded;

    // s_ prefix signals private storage; it avoids accidental external reads.
    // Private list is internal bookkeeping; a public getter could be added later.
    address[] private s_funders;

    // Constructor injection: pass external dependencies (like price feeds) here.
    // This makes the contract easier to test and reuse on different networks.
    constructor(address priceFeed) {
        s_priceFeed = AggregatorV3Interface(priceFeed);
        // TODO: store the price feed address in a private variable
        i_owner = msg.sender;
    }

    // Accept funds and update state.
    function fund() public payable {
        require(
            msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD,
            "Insufficient ETH!"
        );
        s_funders.push(msg.sender); // track funders
        addressToAmountFunded[msg.sender] += msg.value; // update funded amount
    }

    // Owner-only withdrawal pattern.
    function withdraw() public onlyOwner {
        for (uint256 i = 0; i < s_funders.length; i++) {
            // iterate over funders
            address funder = s_funders[i]; // getting the funders address
            addressToAmountFunded[funder] = 0; // resetting funder balances
        }

        s_funders = new address[](0); // resetting the funders array

        (bool success, ) = payable(msg.sender).call{
            value: address(this).balance
        }("");
        require(success, "Call failed"); // transferring balance to owner
    }

    // Getter to demonstrate why some state is private.
    function getVersion() public view returns (uint256) {
        return s_priceFeed.version();
    }

    modifier onlyOwner() {
        if (msg.sender != i_owner) revert PracticeFundMe__NotOwner(); // access control
        _;
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }
}
