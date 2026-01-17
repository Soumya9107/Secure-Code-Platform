// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title MockReentrancyAttacker
 * @notice Simulates a contract attempting to reenter a vulnerable target.
 * @dev Used by the ExploitSimulationEngine or SystemTest to prove logic flaw detection.
 */
contract MockReentrancyAttacker {
    address public target;
    bool public attackSuccess;

    constructor(address _target) {
        target = _target;
    }

    // Fallback function triggered when receiving Ether
    fallback() external payable {
        if (address(target).balance >= 1 ether) {
            // Attempt reentrancy
            (bool success, ) = target.call(abi.encodeWithSignature("withdraw()"));
            if (success) {
                attackSuccess = true;
            }
        }
    }

    function launchAttack() external {
        // Initial call
        (bool success, ) = target.call(abi.encodeWithSignature("withdraw()"));
        require(success, "Attack failed init");
    }
}
