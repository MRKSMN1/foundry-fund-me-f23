// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console2} from "../../lib/forge-std/src/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

// Tests validate behavior; they should be small, fast, and deterministic.
// In general, tests deploy contracts directly instead of calling scripts.
contract FundMeTest is Test {
    // Private state keeps test fixtures internal to this test suite.
    FundMe fundMe;

    // A fake user address (non-owner) helps test access control paths.
    address USER = makeAddr("user");

    //fake user ether balance
    uint256 constant SEND_VALUE = 1 ether;
    uint256 constant STARTING_USER_BALANCE = 10 ether;

    function setUp() public {
        // Constructor injection keeps dependencies explicit in tests.
        fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        // Script usage here mirrors a deployment flow for learning.
        fundMe = new DeployFundMe().run();
        vm.deal(USER, STARTING_USER_BALANCE);
    }

    // Assertions are the core of testing: they state expected outcomes.
    function testMinimumDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsDeployer() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view {
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
    }

    function testRevertWhenNotEnoughEth() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testFundedUpdatesDataStructures() public {
        vm.prank(USER); // The next call will be from USER
        fundMe.fund{value: SEND_VALUE}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testAddsFunderToArrayOfFunders() public {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        address funder = fundMe.getFunder(0);
        assertEq(funder, USER);

        // Note: vm.prank is used when you need to simulate calls from another user.
        // Note: expectRevert is used to assert that invalid actions revert.
    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testSingleFunderWithdrawsCorrectly() public funded {
        // Arange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;

        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        //Assert

        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testWithDrawFromMultipleFunders() public funded {
        // Arrange
        uint160 startingNumberOfFunders = 10;
        uint160 startingFundersIndex = 1;

        for (
            uint160 i = startingFundersIndex;
            i < startingNumberOfFunders;
            i++
        ) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        // Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            fundMe.getOwner().balance
        );
    }

    function testWithDrawFromMultipleFundersCheaper() public funded {
        // Arrange
        uint160 startingNumberOfFunders = 10;
        uint160 startingFundersIndex = 1;

        for (
            uint160 i = startingFundersIndex;
            i < startingNumberOfFunders;
            i++
        ) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.startPrank(fundMe.getOwner());
        fundMe.cheaperWithdraw();
        vm.stopPrank();

        // Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            fundMe.getOwner().balance
        );
    }
}
