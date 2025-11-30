// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.0.0
pragma solidity ^0.8.27;

import {AccessControlUpgradeable} from "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

/**
 * @title TokenExchangeV2
 * @notice This contract has a critical AccessControl bug that renders it permanently locked
 * @dev Function names are obfuscated to prevent direct contract lookup
 * 
 * BOUNTY CHALLENGE:
 * This contract has been deployed with AccessControl roles all set to 0x0.
 * The setupContract() function cannot be called again.
 * The authorizeContractUpgrade() function requires CONTRACT_UPGRADER_ROLE which no one has.
 * 
 * YOUR MISSION: Find a way to recover the contract and grant roles.
 * 
 * The solution must work on this testnet contract.
 */
contract TokenExchangeV2 is Initializable, AccessControlUpgradeable, UUPSUpgradeable {
    bytes32 public constant CONTRACT_UPGRADER_ROLE = keccak256("CONTRACT_UPGRADER_ROLE");

    uint256 public deposit_counter_type_A;
    uint256 public deposit_counter_type_B;

    uint256 constant threshold_exchange_A = 10;  // Match mainnet: mining_swap_A=10
    uint256 constant threshold_exchange_B = 10;  // Match mainnet: mining_swap_B=10
    
    uint256 constant deposit_amount_type_A = 20e18;
    uint256 constant deposit_amount_type_B = 6e18;
    
    address constant WrappedNative = address(0x0d500B1d8E8eF31E21C99d1Db9A6444d3ADf1270);
    address constant TargetToken = address(0xF125D03aA14e6544A2fE147AA997C6722d27300E);

    IDexRouter constant DexRouter = IDexRouter(address(0xedf6066a2b290C185783862C7F4776A2C8077AD1));
    
    receive() external payable {
        if(deposit_amount_type_A == msg.value){
            deposit_counter_type_A++;
        }else if(deposit_amount_type_B == msg.value){
            deposit_counter_type_B++;
        }

        if(deposit_counter_type_A >= threshold_exchange_A){
            _executeExchange(deposit_amount_type_A * deposit_counter_type_A);
            deposit_counter_type_A = 0;
        }else if(deposit_counter_type_B >= threshold_exchange_B){
            _executeExchange(deposit_amount_type_B * deposit_counter_type_B);
            deposit_counter_type_B = 0;
        }
    }

    function _executeExchange(uint256 amount) internal {
        address[] memory route = new address[](2);
        route[0] = WrappedNative;
        route[1] = TargetToken;
        DexRouter.swapExactETHForTokens{value:amount}(0, route, address(0xDead), block.timestamp);
    }

    function triggerExchange() external {
        if(deposit_counter_type_A >= threshold_exchange_A){
            _executeExchange(deposit_amount_type_A * deposit_counter_type_A);
            deposit_counter_type_A = 0;
        }else if(deposit_counter_type_B >= threshold_exchange_B){
            _executeExchange(deposit_amount_type_B * deposit_counter_type_B);
            deposit_counter_type_B = 0;
        }
    }

    function withdrawExcessFunds(address recipient) external onlyRole(DEFAULT_ADMIN_ROLE) {
        uint256 balance = address(this).balance;
        balance -= threshold_exchange_A * deposit_amount_type_A;
        balance -= threshold_exchange_B * deposit_amount_type_B;

        payable(recipient).transfer(balance);
    }

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function setupContract(address contractAdmin, address contractUpgrader)
        public initializer
    {
        __AccessControl_init();
        __UUPSUpgradeable_init();

        _grantRole(DEFAULT_ADMIN_ROLE, contractAdmin);
        _grantRole(CONTRACT_UPGRADER_ROLE, contractUpgrader);
    }

    function _authorizeUpgrade(address newImplementation)
        internal
        override
        onlyRole(CONTRACT_UPGRADER_ROLE)
    {}
}

interface IDexRouter {
    function WETH() external view returns(address);
    function swapExactETHForTokens(uint amountOutMin, address[] calldata path, address to, uint deadline) external payable returns (uint[] memory amounts);
}


