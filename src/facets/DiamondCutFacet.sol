// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;
import {IDiamondCut} from "../Interfaces/IDiamondCut.sol";
import "../libraries/LibraryDiamond.sol";

contract DiamondCutFacet is IDiamondCut {
    function diamondCut(
        FacetCut[] calldata _diamondCut,
        address _init,
        bytes calldata _calldata
    ) external override {
        LibraryDiamondStorage.enforceIsContractOwner();
        LibraryDiamondStorage.diamondCut(_diamondCut, _init, _calldata);
    }
}
