// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../libraries/LibTypes.sol";

/**
 * @title ContractSpecificationRegistry
 * @notice Stores and manages structured contract specifications.
 * @dev Acts as the source of truth for what needs to be generated and audited.
 */
contract ContractSpecificationRegistry {
    // --- State Variables ---

    uint256 public nextSpecId;
    mapping(uint256 => LibTypes.ContractSpec) public specs;
    mapping(uint256 => address) public specCreators;

    // --- Events ---

    event SpecRegistered(uint256 indexed specId, string name, address indexed creator);

    // --- Functions ---

    /**
     * @notice Registers a new contract specification.
     * @param _name Name of the contract.
     * @param _description Description of functionality.
     * @param _requiresAccessControl Whether access control is mandatory.
     * @param _requiresReentrancyGuard Whether reentrancy protection is mandatory.
     * @param _upgradeable Whether the contract should be upgradeable.
     * @param _functionSignatures List of required function signatures.
     * @return specId The ID of the newly registered spec.
     */
    function registerSpec(
        string memory _name,
        string memory _description,
        bool _requiresAccessControl,
        bool _requiresReentrancyGuard,
        bool _upgradeable,
        string[] memory _functionSignatures
    ) external returns (uint256 specId) {
        specId = nextSpecId++;

        LibTypes.ContractSpec storage spec = specs[specId];
        spec.name = _name;
        spec.description = _description;
        spec.requiresAccessControl = _requiresAccessControl;
        spec.requiresReentrancyGuard = _requiresReentrancyGuard;
        spec.upgradeable = _upgradeable;
        spec.functionSignatures = _functionSignatures;

        specCreators[specId] = msg.sender;

        emit SpecRegistered(specId, _name, msg.sender);
    }

    /**
     * @notice Retrieves a specification by ID.
     * @param _specId The ID of the spec to retrieve.
     */
    function getSpec(uint256 _specId) external view returns (LibTypes.ContractSpec memory) {
        return specs[_specId];
    }
}
