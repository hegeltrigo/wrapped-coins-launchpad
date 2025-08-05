// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./ERC20Wrapped.sol";

contract WrapperFactory is AccessControl {
    bytes32 public constant OPERATOR_ROLE = keccak256("OPERATOR_ROLE");
    bytes32 public constant TREASURER_ROLE = keccak256("TREASURER_ROLE");
    
    uint256 public feeOnDeposit;
    address public feeReceiver;
    mapping(address => address) public tokenToWrapper;
    
    event WrapperCreated(address indexed token, address wrapper);
    event FeeReceiverUpdated(address newReceiver);
    event FeeOnDepositUpdated(uint256 newFee);
    
    constructor(address admin, uint256 initialFee, address initialReceiver) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _setRoleAdmin(OPERATOR_ROLE, DEFAULT_ADMIN_ROLE);
        _setRoleAdmin(TREASURER_ROLE, DEFAULT_ADMIN_ROLE);
        
        feeOnDeposit = initialFee;
        feeReceiver = initialReceiver;
    }
    
    function createWrapper(IERC20 token, string memory name, string memory symbol) external returns (address) {
        require(tokenToWrapper[address(token)] == address(0), "Wrapper already exists");
        
        ERC20Wrapped wrapper = new ERC20Wrapped(
            token,
            feeOnDeposit,
            address(this),
            name,
            symbol
        );
        
        tokenToWrapper[address(token)] = address(wrapper);
        emit WrapperCreated(address(token), address(wrapper));
        
        return address(wrapper);
    }
    
    function setFeeReceiver(address newReceiver) external onlyRole(TREASURER_ROLE) {
        require(newReceiver != address(0), "Invalid address");
        feeReceiver = newReceiver;
        emit FeeReceiverUpdated(newReceiver);
    }
    
    function setFeeOnDeposit(uint256 newFee) external onlyRole(OPERATOR_ROLE) {
        require(newFee <= 1000, "Fee too high"); // Máx 10%
        feeOnDeposit = newFee;
        emit FeeOnDepositUpdated(newFee);
    }
}