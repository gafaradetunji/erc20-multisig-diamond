// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "forge-std/Script.sol";
import "../../src/Interfaces/IDiamond.sol";

library DiamondHelper {
    /// @notice Create a FacetCut for adding a facet
    function createAddCut(
        address facetAddress,
        bytes4[] memory selectors
    ) internal pure returns (IDiamond.FacetCut memory) {
        return
            IDiamond.FacetCut({
                facetAddress: facetAddress,
                action: IDiamond.FacetCutAction.Add,
                functionSelectors: selectors
            });
    }

    /// @notice Create a FacetCut for replacing a facet
    function createReplaceCut(
        address facetAddress,
        bytes4[] memory selectors
    ) internal pure returns (IDiamond.FacetCut memory) {
        return
            IDiamond.FacetCut({
                facetAddress: facetAddress,
                action: IDiamond.FacetCutAction.Replace,
                functionSelectors: selectors
            });
    }

    /// @notice Create a FacetCut for removing selectors
    function createRemoveCut(
        bytes4[] memory selectors
    ) internal pure returns (IDiamond.FacetCut memory) {
        return
            IDiamond.FacetCut({
                facetAddress: address(0),
                action: IDiamond.FacetCutAction.Remove,
                functionSelectors: selectors
            });
    }
}
