// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "forge-std/Script.sol";
import "./libraries/DiamondHelper.sol";
import "../src/Interfaces/IDiamondCut.sol";
import "../src/Interfaces/IDiamond.sol";
import "../src/facets/ERC20MetaUriFacet.sol";
import "../src/facets/MultiSigFacet.sol";
import "../src/facets/SwapFacet.sol";
import "./libraries/FacetSelectors.sol";

contract AddNewFacet is Script {
    using DiamondHelper for *;

    function run() external {
        address diamondAddress = vm.envAddress("DIAMOND_ADDRESS");
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy new facet (example with MultisigFacet)
        MultisigFacet multisigFacet = new MultisigFacet();
        SwapFacet swapFacet = new SwapFacet();
        ERC20MetaURIFacet eRC20MetaUriFacet = new ERC20MetaURIFacet();

        // 2. Collect selectors
        bytes4[] memory selectors = FacetSelectors.getMultisigSelectors();
        bytes4[] memory selectorsSwap = FacetSelectors.getSwapSelectors();
        bytes4[] memory selectorsErc20 = FacetSelectors
            .getERC20MetaURISelectors();

        // 3. Prepare cut
        IDiamond.FacetCut[] memory cut = new IDiamond.FacetCut[](3);
        cut[0] = DiamondHelper.createAddCut(address(multisigFacet), selectors);
        cut[1] = DiamondHelper.createAddCut(address(swapFacet), selectorsSwap);
        cut[2] = DiamondHelper.createAddCut(
            address(eRC20MetaUriFacet),
            selectorsErc20
        );

        // 4. Execute diamondCut
        IDiamondCut(diamondAddress).diamondCut(cut, address(0), "");

        console.log("MultisigFacet added at:", address(multisigFacet));

        vm.stopBroadcast();
    }
}
