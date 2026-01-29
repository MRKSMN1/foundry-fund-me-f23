// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol"; // grants access to vm.prank, assertEq, etc.
import {
    PracticeFundMe,
    PracticeFundMe__NotOwner
} from "../src/PracticeFundMe.sol"; // the contract and its custom error
import {MockV3Aggregator} from "./mocks/MockV3Aggregator.sol"; // a mock chainlink price feed

// while tests should deploy contracts directly in setUp().
contract PracticeFundMeTest is Test {
    receive() external payable {}
    // s_ prefix signals internal storage specific to this test suite.
    // Private limits access so only this contract can mutate the fixture.
    PracticeFundMe private s_fundMe;
    MockV3Aggregator private s_mockPriceFeed;

    uint8 private constant DECIMALS = 8; // MockV3Aggregator uses 8 decimals.
    int256 private constant INITIAL_PRICE = 2000e8; // MockV3Aggregator initial price is 2000e8.
    uint256 private constant SEND_VALUE = 1 ether;

    function setUp() public {
        // Deploy a mock Chainlink price feed for local testing
        // This simulates the real AggregatorV3Interface but allows us
        // to control the price returned (deterministic tests)
        s_mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);

        // Deploy the FundMe contract and inject the mock price feed
        // instead of a real Chainlink oraczle
        // The FundMe contract will now read prices from this mock
        s_fundMe = new PracticeFundMe(address(s_mockPriceFeed));
    }

    function testMinimumUsdIsFive() public view {
        // Educational check of a constant value.
        assertEq(s_fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsDeployer() public view {
        // TODO: compare owner to address(this) if you add a getOwner() getter.
        assertEq(s_fundMe.i_owner(), address(this));
    }

    function testGetVersionReturnsMockVersion() public view {
        // TODO: assert the mock feed version matches expectations (usually 4).
        assertEq(s_fundMe.getVersion(), 4);
    }

    function testFundRevertsWhenNotEnoughEth() public {
        // TODO: use vm.expectRevert and call fund() with too little ETH.
        vm.expectRevert();

        s_fundMe.fund{value: 3e8}();
    }

    function testFundUpdatesFundingData() public {
        // TODO: fund with SEND_VALUE and assert mapping and funder list.
        address USER = makeAddr("user");
        vm.deal(USER, 10 ether); // Fund the user address with 10 ETH
        vm.prank(USER);
        s_fundMe.fund{value: SEND_VALUE}();

        uint256 amountFunded = s_fundMe.addressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testOnlyOwnerCanWithdraw() public {
        // TODO: vm.prank a non-owner, expect revert, call withdraw().
        vm.prank(makeAddr("notOwner"));
        vm.expectRevert(PracticeFundMe__NotOwner.selector);
        s_fundMe.withdraw();
    }

    function testWithdrawWithSingleFunder() public {
        // TODO: fund, withdraw, assert balances and state reset.
        address USER = makeAddr("user");
        vm.deal(USER, 10 ether); // Fund the user address with 10 ETH
        vm.prank(USER);
        s_fundMe.fund{value: SEND_VALUE}();

        uint256 startingbalance = address(this).balance;
        uint256 contractBalance = address(s_fundMe).balance;
        s_fundMe.withdraw();
        uint256 endingBalance = address(this).balance;

        assertEq(endingBalance, startingbalance + contractBalance);

        // contract balance should be reset
        assertEq(address(s_fundMe).balance, 0);

        // mapping reset
        assertEq(s_fundMe.addressToAmountFunded(USER), 0);

        // TODO: add a public getter or event if you want to assert funders reset
    }

    function testWithdrawWithMultipleFunders() public {
        // TODO: fund from multiple addresses, withdraw, assert reset.
        address USER_1 = makeAddr("user1");
        address USER_2 = makeAddr("user2");
        address USER_3 = makeAddr("user3");

        vm.deal(USER_1, 10 ether);
        vm.deal(USER_2, 10 ether);
        vm.deal(USER_3, 10 ether);

        vm.prank(USER_1);
        s_fundMe.fund{value: SEND_VALUE}();

        vm.prank(USER_2);
        s_fundMe.fund{value: SEND_VALUE}();

        vm.prank(USER_3);
        s_fundMe.fund{value: SEND_VALUE}();

        uint256 startingBalance = address(this).balance;
        uint256 contractBalance = address(s_fundMe).balance;
        s_fundMe.withdraw();

        uint256 endingBalance = address(this).balance;
        assertEq(endingBalance, startingBalance + contractBalance);

        // contract balance should be reset
        assertEq(address(s_fundMe).balance, 0);

        // rmapping reset
        assertEq(s_fundMe.addressToAmountFunded(USER_1), 0);
        assertEq(s_fundMe.addressToAmountFunded(USER_2), 0);
        assertEq(s_fundMe.addressToAmountFunded(USER_3), 0);
    }

    function testReceiveAndFallbackFund() public {
        // TODO: send ETH directly and via call data to trigger receive/fallback.
        address sender = makeAddr("sender");
        vm.deal(sender, 10 ether);

        // Test receive()
        vm.prank(sender);
        (bool success, ) = address(s_fundMe).call{value: SEND_VALUE}("");
        assertTrue(success);
        assertEq(s_fundMe.addressToAmountFunded(sender), SEND_VALUE);

        // Test fallback()
        vm.prank(sender);
        (success, ) = address(s_fundMe).call{value: SEND_VALUE}("0x1234");
        assertTrue(success);
        assertEq(s_fundMe.addressToAmountFunded(sender), SEND_VALUE * 2);
    }

    function testWithdrawRevertsForNonOwner() public {
        vm.prank(makeAddr("notOwner"));
        vm.expectRevert(PracticeFundMe__NotOwner.selector);
        s_fundMe.withdraw();

        // vm.prank is used when you need to act as another address in tests.
        // expectRevert is used to assert that invalid actions fail as designed.
    }
}
