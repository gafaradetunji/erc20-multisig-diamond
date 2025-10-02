// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";

contract ERC20MetaURIFacet {
    function tokenURI(
        uint256 /*_tokenId*/
    ) external pure returns (string memory) {
        string memory name = "Amas Token";
        string memory description = "A token with an on-chain SVG logo.";
        string memory image = svgLogo();

        return
            string(
                abi.encodePacked(
                    "data:application/json;base64,",
                    Base64.encode(
                        bytes(
                            abi.encodePacked(
                                '{"name":"',
                                name,
                                '", "description":"',
                                description,
                                '", "image": "',
                                image,
                                '"}'
                            )
                        )
                    )
                )
            );
    }

    function svgLogo() internal pure returns (string memory) {
        string memory svg = string(
            abi.encodePacked(
                '<svg width="100" height="100" xmlns="http://www.w3.org/2000/svg">',
                '<defs><linearGradient id="dullGradient" x1="0%" y1="0%" x2="100%" y2="100%">',
                '<stop offset="0%" style="stop-color:rgb(173,216,170);stop-opacity:1" />',
                '<stop offset="100%" style="stop-color:rgb(200,160,120);stop-opacity:1" />',
                "</linearGradient></defs>",
                '<rect width="100" height="100" fill="url(#dullGradient)" stroke="black" stroke-width="2"/>',
                '<text x="50%" y="55%" text-anchor="middle" font-size="60" font-family="Arial, sans-serif" fill="navy">Z</text>',
                "</svg>"
            )
        );

        return
            string(
                abi.encodePacked(
                    "data:image/svg+xml;base64,",
                    Base64.encode(bytes(svg))
                )
            );
    }
}
