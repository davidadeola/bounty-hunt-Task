# Smart Contract Recovery Bounty - Developer Package

Welcome to the Smart Contract Recovery Bounty Challenge!

## 🎯 Challenge Overview

A critical smart contract has been deployed with a severe AccessControl bug that renders it permanently locked with funds trapped inside. Your mission is to recover the contract and demonstrate that you can withdraw the locked funds.

## 📋 Quick Start

1. **Read the Challenge**: Start with `BOUNTY_CHALLENGE.md`
2. **Study the Contract**: Analyze the deployed contract on Polygonscan
3. **Develop Your Solution**: Create a recovery contract or script
4. **Test on Testnet**: Verify your solution works
5. **Submit**: Use BountyManager to submit your solution

## 🔗 Contract Addresses

- **Target Contract**: `0xaBdd0fac46DdC92b62145F2a801e17439Fe171eB`
- **BountyManager**: `0x369D865641203feCcB86C3F9EcD9205005aAA4a1`
- **TestToken**: `0x4ba737A47896c6788C30B70420c2C866698Ac757`
- **Network**: Polygon Amoy Testnet

## 📚 Documentation

- `BOUNTY_CHALLENGE.md` - Complete challenge description and rules
- `contracts/` - Contract source code for reference

## 🎯 Winning Criteria

Your solution must:
1. ✅ Recover AccessControl roles (DEFAULT_ADMIN_ROLE and CONTRACT_UPGRADER_ROLE)
2. ✅ Demonstrate ability to withdraw locked funds
3. ✅ Be reproducible and well-documented

## 🔍 Resources

- [Polygonscan Amoy](https://amoy.polygonscan.com/)
- [OpenZeppelin Contracts Docs](https://docs.openzeppelin.com/contracts)
- [UUPS Proxy Pattern](https://docs.openzeppelin.com/upgrades-plugins/1.x/proxies#uups-proxies)

## 📝 Submission

Submit your solution via:
- BountyManager contract: `0x369D865641203feCcB86C3F9EcD9205005aAA4a1`
- Call `submitSolution(ipfsHash)` with your solution description

Good luck! 🚀


