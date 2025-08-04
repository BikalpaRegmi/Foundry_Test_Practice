// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract ERC20Bank {
    address private owner;

    // user => token => amount
    mapping(address => mapping(address => uint256)) private balances;

    constructor() {
        owner = msg.sender;
    }

    /// @notice Deposit specified ERC20 token into the bank

    function deposit(address token, uint256 amount) external {
        require(amount > 0, "Nothing to deposit");

        // Transfer from user to bank
        bool success = IERC20(token).transferFrom(msg.sender, address(this), amount);
        require(success, "Transfer failed");

        balances[msg.sender][token] += amount;
    }

    /// @notice Withdraw deposited tokens
    function withdraw(address token, uint256 amount) external {
        require(amount > 0, "Nothing to withdraw");
        require(balances[msg.sender][token] >= amount, "Insufficient balance");

        balances[msg.sender][token] -= amount;
        bool success = IERC20(token).transfer(msg.sender, amount);
        require(success, "Withdraw transfer failed");
    }

    /// @notice View your balance of a token
    function getBalance(address user, address token) external view returns (uint256) {
        return balances[user][token];
    }

    /// @notice Emergency rescue function — only owner can call
    function rescueToken(address token, uint256 amount) external {
        require(msg.sender == owner, "Not owner");
        IERC20(token).transfer(owner, amount);
    }

    function getOwner() external view returns(address){
        return owner ;
    }
}

interface IERC20Bank {
    function deposit(address token, uint256 amount) external;

    function withdraw(address token, uint256 amount) external;

    function getBalance(address user, address token) external view returns (uint256);

    function rescueToken(address token, uint256 amount) external;

    function getOwner() external view returns (address);

}