// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {PracticeHelperConfig} from "./PracticeHelperConfig.s.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe) {
        // 1. Create helper config
        PracticeHelperConfig helperConfig = new PracticeHelperConfig();

        // 2. Get the struct
        PracticeHelperConfig.NetworkConfig memory config = helperConfig
            .getActiveNetworkConfig();

        // 3. Extract the address from the struct
        address priceFeed = config.priceFeed;

        // 4. Deploy FundMe
        vm.startBroadcast();
        FundMe fundMe = new FundMe(priceFeed);
        vm.stopBroadcast();

        return fundMe;
    }
}
