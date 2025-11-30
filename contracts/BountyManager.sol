// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title BountyManager
 * @notice Manages the bounty for solving the TokenExchangeV2 recovery challenge
 * @dev This contract holds the bounty reward and verifies solutions
 */
contract BountyManager is Ownable, ReentrancyGuard {
    
    // The target contract that needs to be recovered
    address public immutable targetContract;
    
    // Bounty reward amount
    uint256 public bountyAmount;
    
    // Bounty status
    bool public bountyClaimed;
    address public winner;
    
    // Submission tracking
    mapping(address => bool) public hasSubmitted;
    mapping(address => string) public submissions; // IPFS hash or solution description
    
    // Events
    event BountyFunded(uint256 amount, address funder);
    event SolutionSubmitted(address indexed solver, string solutionHash);
    event BountyClaimed(address indexed winner, uint256 amount);
    event BountyVerified(address indexed solver, bool isValid);
    
    constructor(address _targetContract) Ownable(msg.sender) {
        require(_targetContract != address(0), "Invalid target contract");
        targetContract = _targetContract;
    }
    
    /**
     * @notice Fund the bounty
     */
    function fundBounty() external payable {
        require(msg.value > 0, "Must send ETH");
        require(!bountyClaimed, "Bounty already claimed");
        
        bountyAmount += msg.value;
        emit BountyFunded(msg.value, msg.sender);
    }
    
    /**
     * @notice Submit a solution (does not claim bounty, just records submission)
     * @param solutionHash IPFS hash or description of the solution
     */
    function submitSolution(string calldata solutionHash) external {
        require(!bountyClaimed, "Bounty already claimed");
        require(bytes(solutionHash).length > 0, "Solution hash required");
        
        hasSubmitted[msg.sender] = true;
        submissions[msg.sender] = solutionHash;
        
        emit SolutionSubmitted(msg.sender, solutionHash);
    }
    
    /**
     * @notice Verify if a solution is valid and claim bounty
     * @dev Owner verifies off-chain, then calls this to claim
     * @param solver Address of the solver who submitted the solution
     * @param isValid Whether the solution is valid
     */
    function verifyAndClaim(address solver, bool isValid) external onlyOwner nonReentrant {
        require(!bountyClaimed, "Bounty already claimed");
        require(hasSubmitted[solver], "No submission from this address");
        require(bountyAmount > 0, "No bounty to claim");
        
        emit BountyVerified(solver, isValid);
        
        if (isValid) {
            bountyClaimed = true;
            winner = solver;
            
            uint256 reward = bountyAmount;
            bountyAmount = 0; // Prevent reentrancy
            
            (bool success, ) = payable(solver).call{value: reward}("");
            require(success, "Transfer failed");
            
            emit BountyClaimed(solver, reward);
        }
    }
    
    /**
     * @notice Manual verification function - checks if roles are set AND funds can be recovered
     * @dev This can be called by anyone to check if the problem is solved
     * @return adminRoleCount Number of addresses with DEFAULT_ADMIN_ROLE
     * @return upgraderRoleCount Number of addresses with CONTRACT_UPGRADER_ROLE
     * @return contractBalance Current ETH balance of the target contract
     * @return canWithdrawFunds True if an admin can withdraw funds (has role AND contract has balance)
     * @return isSolved True if both roles have at least one member AND funds can be recovered
     */
    function checkSolution() external view returns (
        uint256 adminRoleCount,
        uint256 upgraderRoleCount,
        uint256 contractBalance,
        bool canWithdrawFunds,
        bool isSolved
    ) {
        // Import the interface
        ITokenExchangeV2 target = ITokenExchangeV2(targetContract);
        
        bytes32 DEFAULT_ADMIN_ROLE = 0x00; // DEFAULT_ADMIN_ROLE is always 0x00
        bytes32 CONTRACT_UPGRADER_ROLE = keccak256("CONTRACT_UPGRADER_ROLE");
        
        try target.getRoleMemberCount(DEFAULT_ADMIN_ROLE) returns (uint256 count) {
            adminRoleCount = count;
        } catch {
            adminRoleCount = 0;
        }
        
        try target.getRoleMemberCount(CONTRACT_UPGRADER_ROLE) returns (uint256 count) {
            upgraderRoleCount = count;
        } catch {
            upgraderRoleCount = 0;
        }
        
        // Check contract balance
        contractBalance = address(targetContract).balance;
        
        // Check if funds can be withdrawn (admin exists AND contract has recoverable balance)
        // Recoverable balance = total balance minus reserved amounts for exchanges
        // Reserved: threshold_exchange_A * deposit_amount_type_A + threshold_exchange_B * deposit_amount_type_B
        // = 10 * 20e18 + 10 * 6e18 = 200e18 + 60e18 = 260e18 (matches mainnet)
        uint256 reservedAmount = 260e18; // Reserved for exchange operations (matches mainnet)
        uint256 recoverableBalance = contractBalance > reservedAmount ? contractBalance - reservedAmount : 0;
        
        canWithdrawFunds = (adminRoleCount > 0 && recoverableBalance > 0);
        
        // Solution is complete if roles are set AND funds can be recovered
        isSolved = (adminRoleCount > 0 && upgraderRoleCount > 0 && canWithdrawFunds);
    }
    
    /**
     * @notice Check if a specific address can withdraw funds from the target contract
     * @param adminAddress Address to check
     * @return hasAdminRole True if address has DEFAULT_ADMIN_ROLE
     * @return contractBalance Current balance of target contract
     * @return recoverableAmount Amount that can be recovered (balance - reserved)
     * @return canWithdraw True if address can withdraw funds
     */
    function checkFundRecovery(address adminAddress) external view returns (
        bool hasAdminRole,
        uint256 contractBalance,
        uint256 recoverableAmount,
        bool canWithdraw
    ) {
        ITokenExchangeV2 target = ITokenExchangeV2(targetContract);
        bytes32 DEFAULT_ADMIN_ROLE = 0x00;
        
        try target.hasRole(DEFAULT_ADMIN_ROLE, adminAddress) returns (bool hasRole) {
            hasAdminRole = hasRole;
        } catch {
            hasAdminRole = false;
        }
        
        contractBalance = address(targetContract).balance;
        uint256 reservedAmount = 260e18; // Reserved for exchange operations (matches mainnet: 10 * 20e18 + 10 * 6e18)
        recoverableAmount = contractBalance > reservedAmount ? contractBalance - reservedAmount : 0;
        
        canWithdraw = (hasAdminRole && recoverableAmount > 0);
    }
    
    /**
     * @notice Withdraw bounty if no valid solution (owner only, after deadline)
     */
    function withdrawBounty(address to) external onlyOwner {
        require(!bountyClaimed, "Bounty already claimed");
        require(to != address(0), "Invalid address");
        
        uint256 amount = bountyAmount;
        bountyAmount = 0;
        
        (bool success, ) = payable(to).call{value: amount}("");
        require(success, "Transfer failed");
    }
    
    /**
     * @notice Get contract info
     */
    function getBountyInfo() external view returns (
        address _targetContract,
        uint256 _bountyAmount,
        bool _bountyClaimed,
        address _winner
    ) {
        return (targetContract, bountyAmount, bountyClaimed, winner);
    }
    
    receive() external payable {
        require(msg.value > 0, "Must send ETH");
        require(!bountyClaimed, "Bounty already claimed");
        
        bountyAmount += msg.value;
        emit BountyFunded(msg.value, msg.sender);
    }
}

/**
 * @notice Interface for TokenExchangeV2 to check roles and fund recovery
 */
interface ITokenExchangeV2 {
    function getRoleMemberCount(bytes32 role) external view returns (uint256);
    function getRoleMember(bytes32 role, uint256 index) external view returns (address);
    function hasRole(bytes32 role, address account) external view returns (bool);
    function DEFAULT_ADMIN_ROLE() external view returns (bytes32);
    function CONTRACT_UPGRADER_ROLE() external view returns (bytes32);
    function withdrawExcessFunds(address recipient) external; // For verification purposes
}


