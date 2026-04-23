pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/Crowdfunding.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        Crowdfunding crowdfunding = new Crowdfunding();

        vm.stopBroadcast();

        console.log("Crowdfunding deployed to:", address(crowdfunding));
    }
}
