// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {DeployOurToken} from "../script/DeployOurToken.s.sol";
import {OurToken} from "../src/OurToken.sol";
import "forge-std/console2.sol";

import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";

// @openzeppelin/contracts/token/ERC20/ERC20.sol

contract OurTokenTest is Test, IERC20Errors {
    // I used the imported IERC20Errors instead of creating another custom error, though, both works

    // error ERC20InsufficientAllowance(
    //     address spender,
    //     uint256 currentAllowance,
    //     uint256 value
    // );

    // creeated an event
    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );
    event Transfer(address indexed from, address indexed to, uint256 value);

    OurToken public ourToken;
    DeployOurToken public deployer;

    address bob = makeAddr("bob");
    address alice = makeAddr("alice");

    uint256 public constant STARTING_BALNACE = 100 ether;
    uint256 public constant INITIAL_SUPPLY = 1000 ether;

    function setUp() public {
        deployer = new DeployOurToken();
        ourToken = deployer.run();

        vm.prank(msg.sender);
        ourToken.transfer(bob, STARTING_BALNACE);
    }

    function testBobBalance() public view {
        assertEq(STARTING_BALNACE, ourToken.balanceOf(bob));
    }

    function testAllowancesWorks() public {
        uint256 initialAllowance = 1000;
        uint256 transferAmount = 300;

        // Bob approves Alice to spend tokens on their behald
        vm.prank(bob);
        ourToken.approve(alice, initialAllowance);
        console2.log(ourToken.balanceOf(alice));

        vm.prank(alice);
        ourToken.transferFrom(bob, alice, transferAmount);

        assertEq(
            ourToken.allowance(bob, alice),
            initialAllowance - transferAmount
        );

        assertEq(ourToken.balanceOf(alice), transferAmount);
        console2.log(ourToken.balanceOf(alice));
        assertEq(ourToken.balanceOf(bob), STARTING_BALNACE - transferAmount);
    }

    // Total supply
    function testTotalSupply() public view {
        assertEq(ourToken.totalSupply(), INITIAL_SUPPLY);
    }

    // Balance of Deployer
    function testInitialBalanceOfDeployer() public view {
        uint256 expected = INITIAL_SUPPLY - STARTING_BALNACE;
        assertEq(ourToken.balanceOf(msg.sender), expected);
    }

    // Transfer
    function testTransfer() public {
        vm.prank(bob);
        ourToken.transfer(alice, 10 ether);
        assertEq(ourToken.balanceOf(alice), 10 ether);
        assertEq(ourToken.balanceOf(bob), STARTING_BALNACE - 10 ether);
    }

    // Test approve allowance
    function testApproveAllowance() public {
        vm.prank(bob);
        ourToken.approve(alice, 50 ether);

        uint256 allowance = ourToken.allowance(bob, alice);
        assertEq(allowance, 50 ether);
    }

    // Test transferFrom fails without enough allowance
    function testTransferFromFailWithoutEnoughAllowance() public {
        vm.prank(bob);
        ourToken.approve(alice, 10 ether);
        // should revert
        vm.expectRevert(
            abi.encodeWithSelector(
                ERC20InsufficientAllowance.selector,
                alice,
                10 ether,
                20 ether
            )
        );

        vm.prank(alice);
        // alice is trying to spend or transfer more than what is allowed for her to spend by Bob.
        ourToken.transferFrom(bob, alice, 20 ether);
    }

    function testApprovalEventEmitted() public {
        vm.expectEmit(true, true, false, true);
        emit Approval(bob, alice, 25 ether);

        vm.prank(bob);
        ourToken.approve(alice, 25 ether);
    }

    function testTransferEventEmitted() public {
        vm.expectEmit(true, true, false, true);
        emit Transfer(bob, alice, 5 ether);

        vm.prank(bob);
        ourToken.transfer(alice, 5 ether);
    }
}
