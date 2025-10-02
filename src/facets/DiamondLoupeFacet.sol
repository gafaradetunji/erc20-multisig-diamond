// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.30;

import "../Interfaces/IDiamondLoupe.sol";
import "../libraries/LibraryDiamond.sol";

contract DiamondLoupeFacet is IDiamondLoupe {
    constructor() {}

    function facets() external view returns (Facet[] memory facets_) {
        LibraryDiamondStorage.DiamondStorage storage ds = LibraryDiamondStorage
            .diamondStorage();
        uint256 all_facets_ = ds.facetAddresses.length;
        facets_ = new Facet[](all_facets_);
        for (uint256 i; i < all_facets_; i++) {
            address facetAddress_ = ds.facetAddresses[i];
            facets_[i].facetAddress = facetAddress_;
            facets_[i].functionSelectors = ds
                .facetFunctionSelectors[facetAddress_]
                .functionSelectors;
        }
    }

    function facetAddress(
        bytes4 selector_
    ) external view returns (address address_) {
        LibraryDiamondStorage.DiamondStorage storage ds = LibraryDiamondStorage
            .diamondStorage();
        address_ = ds.selectorToFacetAndPosition[selector_].facetAddress;
    }

    function facetAddresses()
        external
        view
        returns (address[] memory addresses_)
    {
        LibraryDiamondStorage.DiamondStorage storage ds = LibraryDiamondStorage
            .diamondStorage();
        addresses_ = ds.facetAddresses;
    }

    function facetFunctionSelectors(
        address facet_address
    ) external view returns (bytes4[] memory functionSelectors_) {
        LibraryDiamondStorage.DiamondStorage storage ds = LibraryDiamondStorage
            .diamondStorage();
        functionSelectors_ = ds
            .facetFunctionSelectors[facet_address]
            .functionSelectors;
    }
}
