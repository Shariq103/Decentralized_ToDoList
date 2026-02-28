// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import "forge-std/Script.sol";
import "../src/ToDoList.sol";

contract DeployToDoList is Script {
    function run() external {
        vm.startBroadcast();

        new ToDoList();

        vm.stopBroadcast();
    }
}
