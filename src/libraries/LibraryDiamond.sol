// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;
import {IDiamond} from "../Interfaces/IDiamond.sol";

error NoSelectorsGivenToAdd();
error NotContractOwner(address _user, address _contractOwner);
error NoSelectorsProvidedForFacetForCut(address _facetAddress);
error CannotAddSelectorsToZeroAddress(bytes4[] _selectors);
error NoBytecodeAtAddress(address _contractAddress, string _message);
error IncorrectFacetCutAction(uint8 _action);
error CannotAddFunctionToDiamondThatAlreadyExists(bytes4 _selector);
error CannotReplaceFunctionsFromFacetWithZeroAddress(bytes4[] _selectors);
error CannotReplaceImmutableFunction(bytes4 _selector);
error CannotReplaceFunctionWithTheSameFunctionFromTheSameFacet(
    bytes4 _selector
);
error CannotReplaceFunctionThatDoesNotExists(bytes4 _selector);
error RemoveFacetAddressMustBeZeroAddress(address _facetAddress);
error CannotRemoveFunctionThatDoesNotExist(bytes4 _selector);
error CannotRemoveImmutableFunction(bytes4 _selector);
error InitializationFunctionReverted(
    address _initializationContractAddress,
    bytes _calldata
);

library LibraryDiamondStorage {
    bytes32 constant DIAMOND_STORAGE_POSITION =
        keccak256("library.storgage.dimamond.upgradeable");

    struct FacetAddressAndPosition {
        address facetAddress;
        uint96 functionSelectorPosition; // position in facetFunctionSelectors.functionSelectors array
    }

    struct FacetFunctionSelectors {
        bytes4[] functionSelectors;
        uint256 facetAddressPosition; // position of facetAddress in facetAddresses array
    }

    struct Transaction {
        address destination;
        uint256 value;
        bytes data;
        bool executed;
    }

    struct DiamondStorage {
        mapping(bytes4 => FacetAddressAndPosition) selectorToFacetAndPosition;
        mapping(address => FacetFunctionSelectors) facetFunctionSelectors;
        address[] facetAddresses;
        mapping(bytes4 => bool) supportedInterfaces;
        address contractOwner;
        address[] owners;
        mapping(address => bool) isOwner;
        uint256 required;
        mapping(uint256 => Transaction) transactions;
        mapping(uint256 => mapping(address => bool)) confirmations;
        uint256 transactionCount;
    }

    function diamondStorage()
        internal
        pure
        returns (DiamondStorage storage ds)
    {
        bytes32 position = DIAMOND_STORAGE_POSITION;
        assembly {
            ds.slot := position
        }
    }

    event OwnershipTransferred(
        address indexed previousOwner,
        address indexed newOwner
    );

    function setContractOwner(address _newOwner) internal {
        DiamondStorage storage ds = diamondStorage();
        address previousOwner = ds.contractOwner;
        ds.contractOwner = _newOwner;
        emit OwnershipTransferred(previousOwner, _newOwner);
    }

    function contractOwner() internal view returns (address contractOwner_) {
        contractOwner_ = diamondStorage().contractOwner;
    }

    function enforceIsContractOwner() internal view {
        if (msg.sender != diamondStorage().contractOwner) {
            revert NotContractOwner(msg.sender, diamondStorage().contractOwner);
        }
    }

    event DiamondCut(
        IDiamond.FacetCut[] _diamondCut,
        address _init,
        bytes _calldata
    );

    // Internal function version of diamondCut
    function diamondCut(
        IDiamond.FacetCut[] memory _diamondCut,
        address _init,
        bytes memory _calldata
    ) internal {
        for (
            uint256 facetIndex;
            facetIndex < _diamondCut.length;
            facetIndex++
        ) {
            bytes4[] memory functionSelectors = _diamondCut[facetIndex]
                .functionSelectors;
            address facetAddress = _diamondCut[facetIndex].facetAddress;
            if (functionSelectors.length == 0) {
                revert NoSelectorsProvidedForFacetForCut(facetAddress);
            }
            IDiamond.FacetCutAction action = _diamondCut[facetIndex].action;
            if (action == IDiamond.FacetCutAction.Add) {
                addFunctions(facetAddress, functionSelectors);
            } else if (action == IDiamond.FacetCutAction.Replace) {
                replaceFunctions(facetAddress, functionSelectors);
            } else if (action == IDiamond.FacetCutAction.Remove) {
                removeFunctions(facetAddress, functionSelectors);
            } else {
                revert IncorrectFacetCutAction(uint8(action));
            }
        }
        emit DiamondCut(_diamondCut, _init, _calldata);
        initializeDiamondCut(_init, _calldata);
    }

    function addFunctions(
        address _facetAddress,
        bytes4[] memory _functionSelectors
    ) internal {
        if (_facetAddress == address(0)) {
            revert CannotAddSelectorsToZeroAddress(_functionSelectors);
        }
        DiamondStorage storage ds = diamondStorage();
        uint96 selectorPosition = uint96(
            ds.facetFunctionSelectors[_facetAddress].functionSelectors.length
        );
        // add new facet address if it does not exist
        if (selectorPosition == 0) {
            ds.facetFunctionSelectors[_facetAddress].facetAddressPosition = ds
                .facetAddresses
                .length;
            ds.facetAddresses.push(_facetAddress);
        }
        enforceHasContractCode(
            _facetAddress,
            "LibDiamondCut: Add facet has no code"
        );
        for (
            uint256 selectorIndex;
            selectorIndex < _functionSelectors.length;
            selectorIndex++
        ) {
            bytes4 selector = _functionSelectors[selectorIndex];
            address oldFacetAddress = ds
                .selectorToFacetAndPosition[selector]
                .facetAddress;
            if (oldFacetAddress != address(0)) {
                revert CannotAddFunctionToDiamondThatAlreadyExists(selector);
            }
            ds.selectorToFacetAndPosition[selector] = FacetAddressAndPosition(
                _facetAddress,
                selectorPosition
            );
            ds.facetFunctionSelectors[_facetAddress].functionSelectors.push(
                selector
            );
            selectorPosition++;
        }
    }

    function replaceFunctions(
        address _facetAddress,
        bytes4[] memory _functionSelectors
    ) internal {
        DiamondStorage storage ds = diamondStorage();
        if (_facetAddress == address(0)) {
            revert CannotReplaceFunctionsFromFacetWithZeroAddress(
                _functionSelectors
            );
        }
        enforceHasContractCode(
            _facetAddress,
            "LibDiamondCut: Replace facet has no code"
        );
        for (
            uint256 selectorIndex;
            selectorIndex < _functionSelectors.length;
            selectorIndex++
        ) {
            bytes4 selector = _functionSelectors[selectorIndex];
            address oldFacetAddress = ds
                .selectorToFacetAndPosition[selector]
                .facetAddress;
            // can't replace immutable functions -- functions defined directly in the diamond in this case
            if (oldFacetAddress == address(this)) {
                revert CannotReplaceImmutableFunction(selector);
            }
            if (oldFacetAddress == _facetAddress) {
                revert CannotReplaceFunctionWithTheSameFunctionFromTheSameFacet(
                    selector
                );
            }
            if (oldFacetAddress == address(0)) {
                revert CannotReplaceFunctionThatDoesNotExists(selector);
            }
            // remove function from old facet
            uint96 selectorPosition = ds
                .selectorToFacetAndPosition[selector]
                .functionSelectorPosition;
            uint256 lastSelectorPosition = ds
                .facetFunctionSelectors[oldFacetAddress]
                .functionSelectors
                .length - 1;
            // replace selector with last selector if not already the last
            if (selectorPosition != lastSelectorPosition) {
                bytes4 lastSelector = ds
                    .facetFunctionSelectors[oldFacetAddress]
                    .functionSelectors[lastSelectorPosition];
                ds.facetFunctionSelectors[oldFacetAddress].functionSelectors[
                        selectorPosition
                    ] = lastSelector;
                ds
                    .selectorToFacetAndPosition[lastSelector]
                    .functionSelectorPosition = selectorPosition;
            }
            ds.facetFunctionSelectors[oldFacetAddress].functionSelectors.pop();

            // add function to new facet
            uint96 newSelectorPosition = uint96(
                ds
                    .facetFunctionSelectors[_facetAddress]
                    .functionSelectors
                    .length
            );
            // add new facet address if it does not exist
            if (newSelectorPosition == 0) {
                ds
                    .facetFunctionSelectors[_facetAddress]
                    .facetAddressPosition = ds.facetAddresses.length;
                ds.facetAddresses.push(_facetAddress);
            }
            ds.facetFunctionSelectors[_facetAddress].functionSelectors.push(
                selector
            );
            ds.selectorToFacetAndPosition[selector] = FacetAddressAndPosition(
                _facetAddress,
                newSelectorPosition
            );
        }
    }

    function removeFunctions(
        address _facetAddress,
        bytes4[] memory _functionSelectors
    ) internal {
        DiamondStorage storage ds = diamondStorage();
        if (_facetAddress != address(0)) {
            revert RemoveFacetAddressMustBeZeroAddress(_facetAddress);
        }
        for (
            uint256 selectorIndex;
            selectorIndex < _functionSelectors.length;
            selectorIndex++
        ) {
            bytes4 selector = _functionSelectors[selectorIndex];
            FacetAddressAndPosition memory oldFacetAddressAndPosition = ds
                .selectorToFacetAndPosition[selector];
            if (oldFacetAddressAndPosition.facetAddress == address(0)) {
                revert CannotRemoveFunctionThatDoesNotExist(selector);
            }

            // can't remove immutable functions -- functions defined directly in the diamond
            if (oldFacetAddressAndPosition.facetAddress == address(this)) {
                revert CannotRemoveImmutableFunction(selector);
            }

            address facetAddress = oldFacetAddressAndPosition.facetAddress;
            uint96 selectorPosition = oldFacetAddressAndPosition
                .functionSelectorPosition;
            uint256 lastSelectorPosition = ds
                .facetFunctionSelectors[facetAddress]
                .functionSelectors
                .length - 1;

            // replace selector with last selector if not already the last
            if (selectorPosition != lastSelectorPosition) {
                bytes4 lastSelector = ds
                    .facetFunctionSelectors[facetAddress]
                    .functionSelectors[lastSelectorPosition];
                ds.facetFunctionSelectors[facetAddress].functionSelectors[
                        selectorPosition
                    ] = lastSelector;
                ds
                    .selectorToFacetAndPosition[lastSelector]
                    .functionSelectorPosition = selectorPosition;
            }
            // delete last selector
            ds.facetFunctionSelectors[facetAddress].functionSelectors.pop();
            delete ds.selectorToFacetAndPosition[selector];

            // delete facet address if it has no more selectors
            if (lastSelectorPosition == 0) {
                uint256 lastFacetAddressPosition = ds.facetAddresses.length - 1;
                uint256 facetAddressPosition = ds
                    .facetFunctionSelectors[facetAddress]
                    .facetAddressPosition;
                if (facetAddressPosition != lastFacetAddressPosition) {
                    address lastFacetAddress = ds.facetAddresses[
                        lastFacetAddressPosition
                    ];
                    ds.facetAddresses[facetAddressPosition] = lastFacetAddress;
                    ds
                        .facetFunctionSelectors[lastFacetAddress]
                        .facetAddressPosition = facetAddressPosition;
                }
                ds.facetAddresses.pop();
                delete ds.facetFunctionSelectors[facetAddress];
            }
        }
    }

    function initializeDiamondCut(
        address _init,
        bytes memory _calldata
    ) internal {
        if (_init == address(0)) {
            return;
        }
        enforceHasContractCode(
            _init,
            "LibDiamondCut: _init address has no code"
        );
        (bool success, bytes memory error) = _init.delegatecall(_calldata);
        if (!success) {
            if (error.length > 0) {
                // bubble up error
                /// @solidity memory-safe-assembly
                assembly {
                    let returndata_size := mload(error)
                    revert(add(32, error), returndata_size)
                }
            } else {
                revert InitializationFunctionReverted(_init, _calldata);
            }
        }
    }

    function enforceHasContractCode(
        address _contract,
        string memory _errorMessage
    ) internal view {
        uint256 contractSize;
        assembly {
            contractSize := extcodesize(_contract)
        }
        if (contractSize == 0) {
            revert NoBytecodeAtAddress(_contract, _errorMessage);
        }
    }
}
