// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC20Bank} from "../../src/SimpleBank.sol";
import {USDC} from "../mocks/mockTokenA.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract SimpleBankTest is Test {
    ERC20Bank bank;
    USDC usdc;

    address user;

    function setUp() external {
        bank = new ERC20Bank();
        usdc = new USDC("USDC coin", "USDC");
        user = makeAddr("USER");

        // Mint USDC to USER (msg.sender is this test contract, so it's allowed)
        usdc.mint(user, 1000);
    }

    function test_Deposits() external {
        // USER approves BANK to spend USDC
        vm.prank(user);
        usdc.approve(address(bank), 1000);

        // USER deposits
        vm.prank(user);
        bank.deposit(address(usdc), 1000);

        uint256 bal = bank.getBalance(user, address(usdc));

        assertEq(bal, 1000);
        assertEq(usdc.balanceOf(address(bank)), 1000);
        assertEq(bank.getBalance(user,address(usdc)),1000) ;
        assertEq(IERC20(address(usdc)).balanceOf(address(user)),0);
    }

    function test_withdraws() external{
vm.startPrank(user);
      IERC20(address(usdc)).approve(address(bank) , 1000) ;
          bank.deposit(address(usdc) , 1000);
          assertEq(usdc.balanceOf(address(bank)), 1000);
          assertEq(bank.getBalance(user,address(usdc)),1000) ;
          bank.withdraw(address(usdc),1000);
vm.stopPrank();

      assertEq(IERC20(address(usdc)).balanceOf(address(bank)), 0);
      assertEq(IERC20(address(usdc)).balanceOf(address(user)), 1000);
      assertEq(bank.getBalance(user, address(usdc)) , 0);
    }

    function test_rescue() external{
     
     vm.startPrank(user) ;
usdc.approve(address(bank) , 1000);
bank.deposit(address(usdc) , 699) ;
assertEq(IERC20(address(usdc)).balanceOf(address(bank)) , 699) ;
     vm.stopPrank() ;

bank.rescueToken(address(usdc) , 689);

      assertEq(IERC20(address(usdc)).balanceOf(address(this)) , 689) ;
      assertEq(IERC20(address(usdc)).balanceOf(address(user)) , 301) ;
      assertEq(IERC20(address(usdc)).balanceOf(address(bank)) , 10) ;
    } 
}
