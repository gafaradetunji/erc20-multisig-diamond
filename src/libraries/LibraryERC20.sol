// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

library LibraryERC20Storage {
    bytes32 constant ERC20_STORAGE_POSITION =
        keccak256("diamond.erc20.storage");

    struct ERC20Store {
        mapping(address => uint256) balances;
        mapping(address => mapping(address => uint256)) allowances;
        uint256 totalSupply;
        string name;
        string symbol;
        uint8 decimals;
    }

    function erc20Storage() internal pure returns (ERC20Store storage es) {
        bytes32 position = ERC20_STORAGE_POSITION;
        assembly {
            es.slot := position
        }
    }
}
