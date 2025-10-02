// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {IDiamondCut} from "../../src/Interfaces/IDiamondCut.sol";
import {IDiamondLoupe} from "../../src/Interfaces/IDiamondLoupe.sol";
import {OwnershipFacet} from "../../src/facets/OwnershipFacet.sol";
import {IERC20} from "../../src/Interfaces/IERC20.sol";
import {LibraryDiamondStorage} from "../../src/libraries/LibraryDiamond.sol";
import "../../src/facets/ERC20MetaUriFacet.sol";
import "../../src/facets/MultiSigFacet.sol";
import "../../src/facets/SwapFacet.sol";

library FacetSelectors {
    function getDiamondCutSelectors()
        internal
        pure
        returns (bytes4[] memory selectors)
    {
        selectors = new bytes4[](1);
        selectors[0] = IDiamondCut.diamondCut.selector;
    }

    function getDiamondLoupeSelectors()
        internal
        pure
        returns (bytes4[] memory selectors)
    {
        selectors = new bytes4[](4);
        selectors[0] = IDiamondLoupe.facets.selector;
        selectors[1] = IDiamondLoupe.facetFunctionSelectors.selector;
        selectors[2] = IDiamondLoupe.facetAddresses.selector;
        selectors[3] = IDiamondLoupe.facetAddress.selector;
    }

    function getOwnershipSelectors()
        internal
        pure
        returns (bytes4[] memory selectors)
    {
        selectors = new bytes4[](2);
        selectors[0] = OwnershipFacet.owner.selector;
        selectors[1] = OwnershipFacet.transferOwnership.selector;
    }

    function getERC20Selectors()
        internal
        pure
        returns (bytes4[] memory selectors)
    {
        selectors = new bytes4[](10);
        selectors[0] = IERC20.totalSupply.selector;
        selectors[1] = IERC20.balanceOf.selector;
        selectors[2] = IERC20.transfer.selector;
        selectors[3] = IERC20.allowance.selector;
        selectors[4] = IERC20.approve.selector;
        selectors[5] = IERC20.transferFrom.selector;
        selectors[6] = IERC20.name.selector;
        selectors[7] = IERC20.symbol.selector;
        selectors[8] = IERC20.decimals.selector;
    }

    function getMultisigSelectors()
        internal
        pure
        returns (bytes4[] memory selectors)
    {
        selectors = new bytes4[](6);
        selectors[0] = MultisigFacet.init.selector;
        selectors[1] = MultisigFacet.addOwner.selector;
        selectors[2] = MultisigFacet.removeOwner.selector;
        selectors[3] = MultisigFacet.submitTransaction.selector;
        selectors[4] = MultisigFacet.confirmTransaction.selector;
        selectors[5] = MultisigFacet.executeTransaction.selector;
    }

    function getSwapSelectors()
        internal
        pure
        returns (bytes4[] memory selectors)
    {
        selectors = new bytes4[](1);
        selectors[0] = SwapFacet.swapEthForTokens.selector;
    }

    function getERC20MetaURISelectors()
        internal
        pure
        returns (bytes4[] memory selectors)
    {
        selectors = new bytes4[](1);
        selectors[0] = ERC20MetaURIFacet.tokenURI.selector;
    }

    function getSelectors(
        address facet_address_
    ) internal view returns (bytes4[] memory selectors) {
        LibraryDiamondStorage.DiamondStorage storage ds = LibraryDiamondStorage
            .diamondStorage();

        bytes4[] storage storedSelectors = ds
            .facetFunctionSelectors[facet_address_]
            .functionSelectors;

        selectors = new bytes4[](storedSelectors.length);

        for (uint256 i = 0; i < storedSelectors.length; i++) {
            selectors[i] = storedSelectors[i];
        }
    }
}
