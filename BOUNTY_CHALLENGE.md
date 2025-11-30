# 🏆 Smart Contract Fund Recovery Bounty Challenge

## Challenge Overview

A critical smart contract has been deployed with a severe AccessControl bug that renders it **permanently locked with funds trapped inside**. Your mission is to find a way to recover the **LOCKED FUNDS** by restoring administrative functionality.

## 🎯 The Problem

The `TokenExchangeV2` contract (deployed on Polygon Amoy Testnet) has the following issue:

1. **All AccessControl roles are set to `0x0`** (zero address)
2. **The `setupContract()` function cannot be called again** (already initialized)
3. **The `authorizeContractUpgrade()` function requires `CONTRACT_UPGRADER_ROLE`** which no one has
4. **Result**: Contract is locked - cannot upgrade, cannot grant roles, **CANNOT WITHDRAW FUNDS**
5. **Funds are trapped**: ETH/MATIC and tokens are locked in the contract and cannot be recovered without admin access

## 📋 Contract Details

### Testnet Deployment

- **Network**: Polygon Amoy Testnet
- **Proxy Contract (TARGET)**: `0xaBdd0fac46DdC92b62145F2a801e17439Fe171eB`
  - [View on Polygonscan](https://amoy.polygonscan.com/address/0xaBdd0fac46DdC92b62145F2a801e17439Fe171eB)
- **Bounty Manager**: `0x369D865641203feCcB86C3F9EcD9205005aAA4a1`
  - [View on Polygonscan](https://amoy.polygonscan.com/address/0x369D865641203feCcB86C3F9EcD9205005aAA4a1)
- **TestToken**: `0x4ba737A47896c6788C30B70420c2C866698Ac757`
  - [View on Polygonscan](https://amoy.polygonscan.com/address/0x4ba737A47896c6788C30B70420c2C866698Ac757)

### Contract Functions

- `receive()` - Accepts ETH deposits
- `triggerExchange()` - Manually trigger token exchange
- `withdrawExcessFunds(address)` - Admin function (requires `DEFAULT_ADMIN_ROLE`)
- `setupContract(address, address)` - Initialization (already called, cannot call again)
- `authorizeContractUpgrade(address)` - Upgrade authorization (requires `CONTRACT_UPGRADER_ROLE`)

### AccessControl Roles

- `DEFAULT_ADMIN_ROLE` (0x00) - Currently has **0 members**
- `CONTRACT_UPGRADER_ROLE` (keccak256("CONTRACT_UPGRADER_ROLE")) - Currently has **0 members**

## 💰 Bounty Reward

**Reward**: ~0.009 MATIC (testnet tokens) - Currently in BountyManager

**Locked Funds**: The contract contains locked funds that need to be recovered:

- **ETH/MATIC**: 0.0215 MATIC (currently below recoverable threshold)
- **Tokens**: 100,000 tokens (locked in contract)

**Note**: The contract reserves 260 MATIC for exchange operations (10 _ 20 MATIC + 10 _ 6 MATIC). Only amounts above this threshold can be recovered via `withdrawExcessFunds()`. To make funds recoverable, the contract balance must exceed 260 MATIC.

The bounty will be paid to the first developer who:

1. Successfully recovers the contract **AND the locked funds**
2. Grants at least one address the `DEFAULT_ADMIN_ROLE`
3. Grants at least one address the `CONTRACT_UPGRADER_ROLE`
4. **Demonstrates ability to withdraw the locked funds** using `withdrawExcessFunds()`
5. Provides a clear explanation of the solution

## ✅ Winning Criteria

Your solution is considered successful if:

1. **Verification Check Passes**: The `BountyManager.checkSolution()` function returns `isSolved = true`

   - `DEFAULT_ADMIN_ROLE` must have at least 1 member
   - `CONTRACT_UPGRADER_ROLE` must have at least 1 member
   - **Contract must have recoverable funds** (balance > reserved amount)
   - **Funds must be withdrawable** by the admin role

2. **Fund Recovery Demonstrated**: You must demonstrate that you can actually withdraw the locked funds

   - Call `withdrawExcessFunds(recipient)` successfully
   - Or provide proof that funds can be recovered

3. **Solution is Reproducible**: The solution can be executed by anyone following your instructions

4. **Solution is Documented**: You provide clear documentation explaining:
   - How the bug occurred
   - Why the contract was locked
   - How your solution works
   - Step-by-step recovery process
   - How to recover the locked funds

## 📝 Submission Process

1. **Study the Contract**: Analyze the deployed `TokenExchangeV2` contract on Polygon Amoy Testnet

2. **Develop Solution**: Create a recovery contract or script that fixes the issue

3. **Test Your Solution**: Verify it works on the testnet contract

4. **Submit Solution**:

   - Call `BountyManager.submitSolution(ipfsHash)` on contract `0x369D865641203feCcB86C3F9EcD9205005aAA4a1`
   - Include IPFS hash or description of your solution
   - Provide documentation explaining your approach

5. **Solution Format**:

   ```solidity
   // Your recovery contract code
   // OR
   // Your recovery script/instructions
   ```

6. **Documentation**: Provide:
   - Explanation of the problem
   - Your solution approach
   - Step-by-step recovery instructions
   - Any contracts/scripts needed

## 🔍 Hints & Resources

### What to Look For:

- UUPS upgradeable proxy pattern
- AccessControl storage layout
- Initialization mechanisms
- Storage slot manipulation possibilities
- Proxy admin patterns
- Emergency recovery functions

### Useful Tools:

- [Polygonscan Amoy](https://amoy.polygonscan.com/)
- [OpenZeppelin Contracts Documentation](https://docs.openzeppelin.com/contracts)
- [UUPS Proxy Pattern](https://docs.openzeppelin.com/upgrades-plugins/1.x/proxies#uups-proxies)
- [AccessControl Documentation](https://docs.openzeppelin.com/contracts/access-control)

### Important Notes:

- The contract uses OpenZeppelin's upgradeable contracts (v5.0.0)
- The proxy is UUPS (Universal Upgradeable Proxy Standard)
- Function names are obfuscated to prevent direct contract lookup
- The bug structure is a real-world scenario

## 🚫 What NOT to Do

- **Don't** try to modify the deployed implementation contract (impossible)
- **Don't** assume you can call `setupContract()` again (it's already initialized)
- **Don't** assume there's a ProxyAdmin (UUPS doesn't use one)
- **Don't** submit solutions that only work in theory - they must work on testnet

## 📊 Verification

After submitting your solution, we will:

1. Review your submission
2. Test it on the testnet contract
3. Verify roles are properly set using `BountyManager.checkSolution()`
4. Verify that funds can be withdrawn
5. If successful, award the bounty

## 🎓 Learning Objectives

This challenge tests your understanding of:

- Upgradeable proxy patterns (UUPS)
- AccessControl mechanisms
- Storage layout in proxy contracts
- Emergency recovery techniques
- Smart contract security

## 📞 Support

For questions or clarifications:

- Check the contract code on Polygonscan
- Review OpenZeppelin documentation
- Submit questions via: [Contact method]

## ⚖️ Rules

1. Only one winner (first valid solution)
2. Solution must work on the deployed testnet contract
3. Solution must be reproducible
4. All submissions become public after bounty is claimed
5. Bounty amount is final and non-negotiable

## 🔐 Security Note

This is a **testnet challenge**. The contract contains real bugs, but:

- No real funds are at risk on testnet
- Solutions will be tested thoroughly
- The bounty is paid in testnet tokens

---

**Good luck! May the best hacker win! 🚀**
