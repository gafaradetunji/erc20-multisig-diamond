// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;
import {IDiamond} from "./Interfaces/IDiamond.sol";
import {LibraryDiamondStorage} from "./libraries/LibraryDiamond.sol";

error FunctionNotFound(bytes4 _functionSelector);

// This is used in diamond constructor
// more arguments are added to this struct
// this avoids stack too deep errors

contract DiamondTokenContract {
    constructor(
        IDiamond.FacetCut[] memory _diamondCut,
        IDiamond.DiamondArgs memory _args
    ) payable {
        LibraryDiamondStorage.setContractOwner(_args.owner);
        LibraryDiamondStorage.diamondCut(
            _diamondCut,
            _args.init,
            _args.initCalldata
        );
    }

    fallback() external payable {
        LibraryDiamondStorage.DiamondStorage storage ds;
        bytes32 position = LibraryDiamondStorage.DIAMOND_STORAGE_POSITION;

        assembly {
            ds.slot := position
        }
        address facet_address = ds
            .selectorToFacetAndPosition[msg.sig]
            .facetAddress;
        if (facet_address == address(0)) revert FunctionNotFound(msg.sig);
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(
                gas(),
                facet_address,
                0,
                calldatasize(),
                0,
                0
            )
            returndatacopy(0, 0, returndatasize())

            switch result
            case 0 {
                revert(0, returndatasize())
            }
            default {
                return(0, returndatasize())
            }
        }
    }

    receive() external payable {}
}
