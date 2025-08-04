// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.20 ;

import {StdInvariant} from "forge-std/StdInvariant.sol" ;
import {Test} from "forge-std/Test.sol" ;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {USDC} from "../mocks/mockTokenA.sol" ;
import {ERC20Bank} from "../../src/SimpleBank.sol" ;
import {Handler} from "./handler.t.sol";

contract Invariant is StdInvariant , Test{
ERC20Bank bank ;
USDC usdc ;
address user ;
Handler handler ;


function setUp() external {
    bank = new ERC20Bank() ;
    usdc = new USDC("usdc coin","USDC") ;
    user = makeAddr("USER");
    usdc.mint(address(user) , 1e5) ;

handler = new Handler(bank, usdc, user , address(this)) ;

bytes4[] memory selectors = new bytes4[](2) ;
selectors[0] = handler.deposit_withDrawUsdc.selector ;
selectors[1] = handler.testRescue.selector ;

targetSelector(FuzzSelector({addr:address(handler) , selectors:selectors})); //Doing this the handler contract only fuzzes withDrawUsdc.
targetContract(address(handler)) ;
}

function statefulFuzz_BankBalanceAlwaysZero() external{
    assertEq(bank.getBalance(address(this) , address(user)) , 0) ;
}
// Yo invariant haina kina vane invariant vaneko chai jati j sukai hos tyo contract ko state chai change hunu hudaina. But bank ko paisa majja le zero na huna sakxa. 
// because statefull fuzz le suru mai rescue token lai cll garira ko xa thats why transfer failed vanirako xa. Statefull fuzz / Invariant fuzzing chai jaile pani state
// check garna ko lagi matra kaam aaudo raixa.
}