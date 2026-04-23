# 🚀 Crowdfunding DApp - Solidity Capstone Project

> A production-ready, secure crowdfunding smart contract built with Foundry

## 📋 Overview

This decentralized crowdfunding platform allows creators to:

- ✅ Create campaigns with funding goals & deadlines
- ✅ Accept ETH pledges from supporters
- ✅ Claim funds only if goal is reached
- ✅ Enable automatic refunds if goal isn't met

## 🔐 Security Features

| Feature              | Implementation                                       |
| -------------------- | ---------------------------------------------------- |
| Reentrancy Guard     | ✅ OpenZeppelin `ReentrancyGuard`                    |
| Input Validation     | ✅ Require checks on all user inputs                 |
| Access Control       | ✅ Only creators can claim their funds               |
| Deadline Enforcement | ✅ Time-based checks on all time-sensitive functions |
| Safe ETH Transfers   | ✅ `call{value: }` with success check                |

## 🛠️ Tech Stack

- **Solidity**: ^0.8.19
- **Framework**: Foundry (Forge + Cast)
- **Testing**: Forge tests with fuzzing support
- **Security**: OpenZeppelin Contracts
- **Deployment**: Sepolia Testnet

## 🚀 Quick Start

### Prerequisites

```bash
# Install Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Clone & install deps
git clone <your-repo>
cd crowdfunding-dapp
forge install
```
