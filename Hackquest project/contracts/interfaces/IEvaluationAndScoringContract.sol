// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../libraries/LibTypes.sol";

interface IEvaluationAndScoringContract {
    event AgentRegistered(address indexed agent, LibTypes.AgentType role);
    event ScoreUpdated(address indexed agent, uint256 newReputation);

    function registerAgent(LibTypes.AgentType _role) external;
    function processExploitResult(address _adversary, address _generator, bool _success) external;
    function processAuditResult(address _auditor, address _generator, uint256 _vulnCount) external;
}
