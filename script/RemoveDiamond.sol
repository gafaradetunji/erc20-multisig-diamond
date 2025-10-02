// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;
import "forge-std/Script.sol";
import "./libraries/DiamondHelper.sol";
import "../src/Interfaces/IDiamondCut.sol";

contract RemoveFunctions is Script {
    using DiamondHelper for *;

    function run() external {
        address diamondAddress = vm.envAddress("DIAMOND_ADDRESS");
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Specify which function selectors to remove
        bytes4[] memory selectorsToRemove = new bytes4[](1);
        selectorsToRemove[0] = bytes4(keccak256("functionToRemove()"));

        IDiamond.FacetCut[] memory cut = new IDiamond.FacetCut[](1);
        cut[0] = DiamondHelper.createRemoveCut(selectorsToRemove);

        IDiamondCut(diamondAddress).diamondCut(cut, address(0), "");

        console.log("Functions removed successfully");

        vm.stopBroadcast();
    }
}
