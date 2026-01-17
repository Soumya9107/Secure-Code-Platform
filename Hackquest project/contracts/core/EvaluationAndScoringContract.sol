// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../libraries/LibTypes.sol";

/**
 * @title EvaluationAndScoringContract
 * @notice Aggregates reports and exploit data to score agents.
 */
contract EvaluationAndScoringContract {

    // --- State Variables ---

    mapping(address => LibTypes.AgentProfile) public agents;
    // Map specId -> Score (0-100)
    mapping(uint256 => uint256) public contractScores;

    // --- Events ---

    event AgentRegistered(address indexed agent, LibTypes.AgentType role);
    event ScoreUpdated(address indexed agent, uint256 newReputation);

    // --- Core Logic ---

    function registerAgent(LibTypes.AgentType _role) external {
        agents[msg.sender].wallet = msg.sender;
        agents[msg.sender].role = _role;
        agents[msg.sender].reputation = 50; // Start middle
        emit AgentRegistered(msg.sender, _role);
    }

    /**
     * @notice Updates score based on a verified exploit (Adversary wins, Generator loses).
     */
    function processExploitResult(address _adversary, address _generator, bool _success) external {
        if (_success) {
            _adjustReputation(_adversary, 10, true);
            _adjustReputation(_generator, 20, false); // Heavy penalty for generator
        } else {
            _adjustReputation(_adversary, 5, false); // Penalty for failed exploit spam
        }
    }

    /**
     * @notice Updates score based on audit findings (Auditor wins, Generator loses).
     */
    function processAuditResult(address _auditor, address _generator, uint256 _vulnCount) external {
        if (_vulnCount > 0) {
            _adjustReputation(_auditor, 5 * _vulnCount, true);
            _adjustReputation(_generator, 5 * _vulnCount, false);
        } else {
             // If audit found nothing, minimal reward or conditional on future safety
             _adjustReputation(_generator, 2, true); // Small bump for passing audit
        }
    }

    function _adjustReputation(address _agent, uint256 _amount, bool _increase) internal {
        LibTypes.AgentProfile storage profile = agents[_agent];
        if (_increase) {
            profile.reputation += _amount;
            profile.successfulTasks++;
        } else {
            if (profile.reputation >= _amount) {
                profile.reputation -= _amount;
            } else {
                profile.reputation = 0;
            }
            profile.failedTasks++;
        }
        emit ScoreUpdated(_agent, profile.reputation);
    }
}
