// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.20 ;

import {Test} from "forge-std/Test.sol";
import {ERC20Bank} from "../../src/SimpleBank.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {USDC} from "../mocks/mockTokenA.sol";

contract SimpleBankFuzzTest is Test{
ERC20Bank bank ;
address user ;
USDC usdc ;
function setUp() external{
    bank = new ERC20Bank() ;
    user = makeAddr("alice") ;
    usdc = new USDC("USD TOKEN" , "USDC");
    

    usdc.mint(user , 1e5) ;
}

function test_fuzz_Deposits(uint256 amt) public{
    uint256 usdcMintAmt = bound(amt , 1, 1e5);
    
    vm.startPrank(user);
    IERC20(address(usdc)).approve(address(bank), usdcMintAmt);
    bank.deposit(address(usdc) , usdcMintAmt);
    vm.stopPrank();

uint256 expectedBalanceOfUser = 1e5 - usdcMintAmt ;

    assertEq(IERC20(address(usdc)).balanceOf(address(bank)) , usdcMintAmt) ;
    assertEq(IERC20(address(usdc)).balanceOf(address(user)) , expectedBalanceOfUser) ;
    assertEq(bank.getBalance(address(user) , address(usdc)) , usdcMintAmt) ;
}

function testWithdraw(uint256 amt) external{
uint256 boundedAmt = bound(amt , 1 , 1e5);


vm.startPrank(user) ;
IERC20(address(usdc)).approve(address(bank) , boundedAmt) ;
bank.deposit(address(usdc) , boundedAmt) ;
assertEq(IERC20(address(usdc)).balanceOf(address(bank)) , boundedAmt) ;
bank.withdraw(address(usdc) , boundedAmt) ;
vm.stopPrank() ;

assertEq(IERC20(address(usdc)).balanceOf(address(bank)) , 0);
assertEq(IERC20(address(usdc)).balanceOf(address(user)) , 1e5);
assertEq(bank.getBalance(address(user) , address(usdc)) , 0);
}

function testRescueFuzz(uint256 amt) external {
uint256 boundedAmt  = bound(amt , 1, 1e5) ;

vm.startPrank(user);
IERC20(address(usdc)).approve(address(bank) , boundedAmt) ;
bank.deposit(address(usdc) , uint256(boundedAmt));
vm.stopPrank();

uint expectedBalanceOfUser = 1e5 - boundedAmt ;

bank.rescueToken(address(usdc) , uint256(boundedAmt)) ;
    assertEq(IERC20(address(usdc)).balanceOf(address(this)) , boundedAmt) ;
    assertEq(IERC20(address(usdc)).balanceOf(address(user)) , expectedBalanceOfUser);
}
}