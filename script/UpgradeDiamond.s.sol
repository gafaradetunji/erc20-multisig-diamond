// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.30;

import "forge-std/Script.sol";
import "../src/Diamond.sol";
import "../src/facets/DiamondCutFacet.sol";
import "../src/facets/DiamondLoupeFacet.sol";
import "../src/facets/ERC20.sol";
import "../src/facets/OwnershipFacet.sol";
import "../src/Interfaces/IDiamond.sol";
import "../src/Interfaces/IDiamondCut.sol";
import "./libraries/DiamondHelper.sol";
import "./libraries/FacetSelectors.sol";

contract UpgradeFacet is Script {
    using DiamondHelper for *;
    using FacetSelectors for *;

    function run() external {
        address diamondAddress = vm.envAddress("DIAMOND_ADDRESS");
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        address newERC20Facet = address(new ERC20Facet());
        console.log("New ERC20Facet deployed at:", newERC20Facet);

        IDiamondCut diamond = IDiamondCut(diamondAddress);

        IDiamond.FacetCut[] memory cut = new IDiamond.FacetCut[](1);
        cut[0] = DiamondHelper.createReplaceCut(
            newERC20Facet,
            FacetSelectors.getERC20Selectors()
        );

        diamond.diamondCut(cut, address(0), "");

        console.log("ERC20Facet upgraded successfully!");
        console.log("Diamond address (unchanged):", diamondAddress);
        console.log("New ERC20Facet implementation:", newERC20Facet);

        vm.stopBroadcast();
    }
}
