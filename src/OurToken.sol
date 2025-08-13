// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract OurToken is ERC20 {
    address public owner;
    address public previousOwner;

    // error
    error NotOwner();
    error InvalidNewOwner(address);

    // event
    event Minted(address indexed initiator, address indexed to, uint256 amount);
    event Burned(
        address indexed initiator,
        address indexed from,
        uint256 amount
    );
    event OwnershipTransferred(
        address indexed previousOwner,
        address indexed newOwner
    );

    constructor(uint256 initialSupply) ERC20("OurToken", "OT") {
        owner = msg.sender;
        previousOwner = address(0);
        emit OwnershipTransferred(address(0), owner);

        _mint(msg.sender, initialSupply);
    }

    modifier onlyOwner() {
        if (msg.sender != owner) {
            revert NotOwner();
        }
        _;
    }

    // only owner can mint
    function mintToken(address account, uint256 amount) public onlyOwner {
        _mint(account, amount);
        emit Minted(msg.sender, account, amount);
    }

    // self-burn (anyone can burn their own tokens)
    function burnMyTokens(uint256 amount) public {
        _burn(msg.sender, amount);
        emit Burned(msg.sender, msg.sender, amount);
    }

    // Only Owner can burn token
    function burnToken(address account, uint256 amount) public onlyOwner {
        _burn(account, amount);
        emit Burned(msg.sender, account, amount);
    }

    // change of ownership
    function transferOwnership(address account) public onlyOwner {
        if (account == address(0)) {
            revert InvalidNewOwner(address(0));
        }
        previousOwner = owner;
        owner = account;
        emit OwnershipTransferred(previousOwner, owner);
    }
}
