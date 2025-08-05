// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import "hardhat/console.sol";

contract ERC20Wrapped is ERC20, ERC20Permit {
    using SafeERC20 for IERC20;
    
    IERC20 public immutable underlyingToken;
    uint256 public immutable feeOnDeposit;
    address public immutable factory;
    
    constructor(
        IERC20 _underlyingToken,
        uint256 _feeOnDeposit,
        address _factory,
        string memory name,
        string memory symbol
    ) ERC20(name, symbol) ERC20Permit(name) {
        underlyingToken = _underlyingToken;
        feeOnDeposit = _feeOnDeposit;
        factory = _factory;
    }
    
    function deposit(uint256 amount) external {
      require(amount > 0, "Amount must be greater than 0");
      
      uint256 fee = (amount * feeOnDeposit) / 10000; // 100 = 1%
      uint256 amountAfterFee = amount - fee;
      
      // Transferir tokens al contrato
      underlyingToken.safeTransferFrom(msg.sender, address(this), amount);
      
      // Mint tokens envueltos al usuario
      _mint(msg.sender, amountAfterFee);
      
      // Enviar fee al receptor
      address feeReceiver = IWrapperFactory(factory).feeReceiver();
      if (fee > 0 && feeReceiver != address(0)) {
          underlyingToken.safeTransfer(feeReceiver, fee);
      }
    }
    
    function withdraw(uint256 amount) external {
      console.log("=== Withdraw ===");
      console.log("Sender:", msg.sender);
      console.log("Amount:", amount);
      console.log("Contract token balance:", underlyingToken.balanceOf(address(this)));
      console.log("User wrapped balance before:", balanceOf(msg.sender));
      
      _burn(msg.sender, amount);
      underlyingToken.safeTransfer(msg.sender, amount);
      
      console.log("User wrapped balance after:", balanceOf(msg.sender));
      console.log("Contract token balance after:", underlyingToken.balanceOf(address(this)));
    }
}

interface IWrapperFactory {
    function feeReceiver() external view returns (address);
}