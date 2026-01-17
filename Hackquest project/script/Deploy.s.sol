// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

// Mock interface for Foundry Script to avoid needing the full lib locally if not installed
// In a real repo this would be `import "forge-std/Script.sol";`
contract Script {
    function startBroadcast() internal {}
    function stopBroadcast() internal {}
}

import "../contracts/core/ContractSpecificationRegistry.sol";
import "../contracts/core/SolidityCodeGenerator.sol";
import "../contracts/core/SolidityVulnerabilityAnalyzer.sol";
import "../contracts/core/FixSynthesisEngine.sol";
import "../contracts/core/ExploitSimulationEngine.sol";
import "../contracts/core/EvaluationAndScoringContract.sol";
import "../contracts/core/ProtocolGovernance.sol";

contract DeployScript is Script {
    function run() external {
        // uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        // vm.startBroadcast(deployerPrivateKey);
        startBroadcast();

        // 1. Deploy Governance
        ProtocolGovernance governance = new ProtocolGovernance();

        // 2. Deploy Registry
        ContractSpecificationRegistry registry = new ContractSpecificationRegistry();

        // 3. Deploy Generator (depends on Registry)
        SolidityCodeGenerator generator = new SolidityCodeGenerator(address(registry));

        // 4. Deploy Analyzer
        SolidityVulnerabilityAnalyzer analyzer = new SolidityVulnerabilityAnalyzer();

        // 5. Deploy Repair Engine
        FixSynthesisEngine fixer = new FixSynthesisEngine();

        // 6. Deploy Exploit Engine
        ExploitSimulationEngine exploiter = new ExploitSimulationEngine();

        // 7. Deploy Scoring
        EvaluationAndScoringContract scorer = new EvaluationAndScoringContract();

        // vm.stopBroadcast();
        stopBroadcast();
    }
}
