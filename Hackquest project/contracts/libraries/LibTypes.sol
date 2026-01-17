// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title LibTypes
 * @notice Shared data structures and types for the Secure Code Generation Platform.
 */
library LibTypes {
    // --- Enums ---

    enum Severity {
        Info,
        Low,
        Medium,
        High,
        Critical
    }

    enum VulnCategory {
        Reentrancy,
        IntegerOverflowUnderflow, // Legacy check, mostly covered by 0.8.x
        AccessControl,
        UncheckedExternalCall,
        DelegateCall,
        TxOrigin,
        GasGriefing,
        InsecureRandomness,
        FrontRunning,
        UninitializedStorage,
        LogicFlaw,
        Other
    }

    enum AgentType {
        Generator,
        Auditor,
        Adversary
    }

    // --- Structs ---

    /**
     * @notice Represents the specification for a contract to be generated.
     * @dev Stored on-chain to validte generation against requirements.
     */
    struct ContractSpec {
        string name;
        string description;
        // Abstracted requirements (could be refined into granular flags/structs)
        bool requiresAccessControl;
        bool requiresReentrancyGuard;
        bool upgradeable;
        string[] functionSignatures; // e.g., "transfer(address,uint256)"
    }

    /**
     * @notice Abstracted data for a function to be analyzed.
     */
    struct FunctionAuditData {
        bytes4 selector;
        bool isPayable;
        bool usesDelegateCall;
        bool usesTxOrigin;
        bool writesToState;
        bool hasReentrancyGuard;
        bool hasOwnerModifier;
    }

    /**
     * @notice Represents a detected vulnerability.
     */
    struct VulnerabilityReport {
        uint256 id;
        VulnCategory category;
        Severity severity;
        string description;
        // Abstracted location (e.g., function selector or opcode index)
        bytes4 functionSelector; 
        uint256 pcOffset;
        address reporter; // The Auditor agent
    }

    /**
     * @notice A proposed patch for a vulnerability.
     */
    struct Patch {
        uint256 vulnerabilityId;
        string description;
        string newCodeSnippet; // Or diff representation
        address proposer; // The Generator agent
    }

    /**
     * @notice Score and reputation for an agent.
     */
    struct AgentProfile {
        address wallet;
        AgentType role;
        uint256 reputation; // 0-100 or higher
        uint256 successfulTasks;
        uint256 failedTasks;
    }
}
