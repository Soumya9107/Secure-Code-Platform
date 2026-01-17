# Secure Code Generation & Vulnerability Detection Platform (Solidity)

A decentralized, on-chain protocol for generating, auditing, and securing smart contracts.

## 📂 Project Structure

```
contracts/
├── core/
│   ├── ContractSpecificationRegistry.sol  # Stores requirements
│   ├── SolidityCodeGenerator.sol          # Generates code
│   ├── SolidityVulnerabilityAnalyzer.sol  # Detects bugs
│   ├── FixSynthesisEngine.sol             # Suggests fixes
│   ├── ExploitSimulationEngine.sol        # Verifies exploits
│   ├── EvaluationAndScoringContract.sol   # Governance/Reputation
│   └── ProtocolGovernance.sol             # Admin controls
├── libraries/
│   └── LibTypes.sol                       # Shared data types
└── test/
    └── SystemTest.sol                     # End-to-end simulation
```

## 🚀 Key Features

1.  **Secure Generation**: Uses verified templates to build `Ownable`, `ReentrancyGuard` enabled contracts.
2.  **On-Chain Audit**: Analyzes function attributes (e.g., `writesToState` + `noGuard`) to flag risks.
3.  **Automated Fixes**: Proposes code patches for detected vulnerabilities.
4.  **Adversarial Scoring**: A game-theoretic model where Auditors, Generators, and Adversaries compete to ensure security.

## 🛠 Usage

### 1. Verification
Run the system test to simulate the full lifecycle:
```solidity
// In Foundry
forge test --match-contract SystemTest
```

### 2. Deployment
Deploy the `SolidityCodeGenerator` and Registry to your EVM chain of choice.

## 📄 Documentation
- [Walkthrough & Architecture](walkthrough.md)
- [Threat Model](threat_model.md)
- [Gas Optimization](GAS_OPTIMIZATION.md)

## ⚠️ Disclaimer
This is a prototype implementation demonstrating the *architecture* of an on-chain security protocol. Production use requires off-chain components (ZK provers, AI agents) for full functionality.
