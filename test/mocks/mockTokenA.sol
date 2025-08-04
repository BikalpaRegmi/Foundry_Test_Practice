// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.20 ;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol" ;
contract USDC is ERC20{

constructor(string memory name , string memory symbol) ERC20(name, symbol){}

function mint(address _to , uint256 _amount) external {
_mint(_to , _amount);
}

}