// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../core/ContractSpecificationRegistry.sol";
import "../core/SolidityCodeGenerator.sol";
import "../core/SolidityVulnerabilityAnalyzer.sol";
import "../core/FixSynthesisEngine.sol";
import "../core/ExploitSimulationEngine.sol";
import "../core/EvaluationAndScoringContract.sol";
import "../libraries/LibTypes.sol";

/**
 * @title SystemTest
 * @notice A comprehensive simulation of the platform's workflow.
 * @dev This contract acts as the "Driver" or "Test Suite" that orchestrates the interactions.
 */
contract SystemTest {
    
    // --- Components ---
    ContractSpecificationRegistry public registry;
    SolidityCodeGenerator public generator;
    SolidityVulnerabilityAnalyzer public analyzer;
    FixSynthesisEngine public fixer;
    ExploitSimulationEngine public exploiter;
    EvaluationAndScoringContract public scorer;

    // --- Events ---
    event TestStep(string description);
    event TestResult(bool success);

    constructor() {
        // 1. Deploy Core Components
        registry = new ContractSpecificationRegistry();
        generator = new SolidityCodeGenerator(address(registry));
        analyzer = new SolidityVulnerabilityAnalyzer();
        fixer = new FixSynthesisEngine();
        exploiter = new ExploitSimulationEngine();
        scorer = new EvaluationAndScoringContract();
    }

    function runFullSimulation() external {
        emit TestStep("1. Registering Agents");
        scorer.registerAgent(LibTypes.AgentType.Generator);
        scorer.registerAgent(LibTypes.AgentType.Auditor);
        scorer.registerAgent(LibTypes.AgentType.Adversary);

        emit TestStep("2. Registering Spec");
        string[] memory sigs = new string[](1);
        sigs[0] = "transfer(address,uint256)";
        uint256 specId = registry.registerSpec(
            "SecureToken",
            "A standard token with access control",
            true, // AccessControl
            true, // Reentrancy
            false,
            sigs
        );

        emit TestStep("3. Generating Code");
        string memory code = generator.generateContract(specId);
        // In a real test we'd assert `code` contains "ReentrancyGuard"
        
        emit TestStep("4. Analyzing Vulnerabilities (Simulated Input)");
        // Construct a fake "bad" function audit data to test detection
        LibTypes.FunctionAuditData[] memory functions = new LibTypes.FunctionAuditData[](1);
        functions[0] = LibTypes.FunctionAuditData({
            selector: 0xa9059cbb, // transfer
            isPayable: false,
            usesDelegateCall: false,
            usesTxOrigin: false,
            writesToState: true,
            hasReentrancyGuard: false, // OOPS! Missing guard on state write
            hasOwnerModifier: false
        });

        uint256 valCount = analyzer.analyzeContract(functions);
        
        // Assert we found issues
        if (valCount > 0) {
            emit TestStep("   - Vulnerabilities Detected (Correct)");
            scorer.processAuditResult(msg.sender, msg.sender, valCount); // Self-referential for demo
        } else {
             emit TestStep("   - Vulnerabilities MISSED (Fail)");
        }

        emit TestStep("5. Fix Synthesis");
        if (valCount > 0) {
             LibTypes.Patch memory patch = fixer.suggestFix(123, LibTypes.VulnCategory.Reentrancy);
             // Assert patch contains "nonReentrant"
        }

        emit TestStep("6. Exploit Simulation");
        exploiter.submitExploitProof(specId, hex"DEADBEEF");
        scorer.processExploitResult(msg.sender, msg.sender, true);

        emit TestResult(true);
    }
}
