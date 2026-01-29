// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {PracticeFundMe} from "../src/PracticeFundMe.sol";
import {PracticeHelperConfig} from "./PracticeHelperConfig.s.sol";

contract PracticeDeploy is Script {
    function run() external returns (PracticeFundMe) {
        PracticeHelperConfig helper = new PracticeHelperConfig();

        PracticeHelperConfig.NetworkConfig memory config = helper
            .getActiveNetworkConfig();

        vm.startBroadcast();
        PracticeFundMe deployed = new PracticeFundMe(config.priceFeed);
        vm.stopBroadcast();

        return deployed;
    }
}
