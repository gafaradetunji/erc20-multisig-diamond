// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "../libraries/LibraryERC20.sol";

contract SwapFacet {
    event Swapped(address indexed user, uint256 ethAmount, uint256 tokenAmount);

    uint256 public constant TOKEN_RATE = 100;

    /// @notice Before calling this function, ensure the diamond address has enough tokens.
    function swapEthForTokens() external payable {
        LibraryERC20Storage.ERC20Store storage ds = LibraryERC20Storage
            .erc20Storage();
        require(msg.value > 0, "Must send ETH");

        uint256 tokenAmount = msg.value * TOKEN_RATE;

        require(
            ds.balances[address(this)] >= tokenAmount,
            "Not enough tokens in contract"
        );

        ds.balances[address(this)] -= tokenAmount;
        ds.balances[msg.sender] += tokenAmount;

        emit Swapped(msg.sender, msg.value, tokenAmount);
    }
}
