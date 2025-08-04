// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.20 ;
import {Test} from "forge-std/Test.sol" ;
import {ERC20Bank} from "../../src/SimpleBank.sol" ;
import {USDC} from "../mocks/mockTokenA.sol" ;

contract Handler is Test{
ERC20Bank bank ;
USDC usdc ;
address user;
address owner ;
constructor(ERC20Bank _bank, USDC _usdc, address _user,address _owner){
bank = _bank;
usdc = _usdc;
user = _user ;
owner = _owner ;
}

function deposit_withDrawUsdc(uint256 _amt) external{
uint256 amt = bound(_amt , 1, 1e5) ;
vm.startPrank(user) ;
usdc.approve(address(bank), amt) ;
bank.deposit(address(usdc) , amt) ;
bank.withdraw(address(usdc),amt) ;
vm.stopPrank() ;
}

function testRescue() external {
    vm.startPrank(owner);
    bank.rescueToken(address(usdc) , 1) ;
    vm.stopPrank() ;
}

}