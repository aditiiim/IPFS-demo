// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";

import {FileStorage} from "../src/FileStorage.sol";

contract DeployScript is Script {


    function setUp() public {}

    function run() public {

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        FileStorage fileStorage = new FileStorage();

        vm.stopBroadcast();

    
        console.log("FileStorage deployed to:", address(fileStorage));
        console.log("Deployer address:", vm.addr(deployerPrivateKey));
    }
}

//0xA7Fb2730Ab66d1feDD587eA6A5f2d943700C6c69