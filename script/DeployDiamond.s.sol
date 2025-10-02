// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "forge-std/Script.sol";

import "../src/Diamond.sol";
import "../src/facets/DiamondCutFacet.sol";
import "../src/facets/DiamondLoupeFacet.sol";
import "../src/facets/OwnershipFacet.sol";
import "../src/facets/ERC20.sol";

import "../src/Interfaces/IDiamond.sol";
import "./libraries/DiamondHelper.sol";
import "./libraries/FacetSelectors.sol";

contract DeployDiamond is Script {
    using DiamondHelper for *;
    using FacetSelectors for *;

    struct Deployment {
        address diamond;
        address diamondCutFacet;
        address diamondLoupeFacet;
        address ownershipFacet;
        address erc20Facet;
    }

    function run() external returns (Deployment memory deployment) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        // === 1. Deploy facets ===
        deployment.diamondCutFacet = address(new DiamondCutFacet());
        deployment.diamondLoupeFacet = address(new DiamondLoupeFacet());
        deployment.ownershipFacet = address(new OwnershipFacet());
        deployment.erc20Facet = address(new ERC20Facet());

        IDiamondCut.FacetCut[] memory cut = new IDiamondCut.FacetCut[](4);

        cut[0] = DiamondHelper.createAddCut(
            deployment.diamondCutFacet,
            FacetSelectors.getDiamondCutSelectors()
        );

        cut[1] = DiamondHelper.createAddCut(
            deployment.diamondLoupeFacet,
            FacetSelectors.getDiamondLoupeSelectors()
        );

        cut[2] = DiamondHelper.createAddCut(
            deployment.ownershipFacet,
            FacetSelectors.getOwnershipSelectors()
        );

        cut[3] = DiamondHelper.createAddCut(
            deployment.erc20Facet,
            FacetSelectors.getERC20Selectors()
        );

        // === 3. Deploy the diamond itself ===
        IDiamond.DiamondArgs memory args = IDiamond.DiamondArgs({
            owner: deployer,
            init: address(0),
            initCalldata: ""
        });

        deployment.diamond = address(new DiamondTokenContract(cut, args));

        // === 4. (Optional) Initialize ERC20 facet ===
        // ERC20Facet(deployment.diamond).init("ZestToken", "ZTK", 18);

        vm.stopBroadcast();

        _logDeployment(deployment);

        return deployment;
    }

    function _logDeployment(Deployment memory deployment) internal pure {
        console.log("=== Diamond Deployment ===");
        console.log("Diamond:", deployment.diamond);
        console.log("DiamondCutFacet:", deployment.diamondCutFacet);
        console.log("DiamondLoupeFacet:", deployment.diamondLoupeFacet);
        console.log("OwnershipFacet:", deployment.ownershipFacet);
        console.log("ERC20Facet:", deployment.erc20Facet);
        console.log("=========================");
    }
}
