// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../libraries/LibTypes.sol";

interface IContractSpecificationRegistry {
    event SpecRegistered(uint256 indexed specId, string name, address indexed creator);

    function registerSpec(
        string memory _name,
        string memory _description,
        bool _requiresAccessControl,
        bool _requiresReentrancyGuard,
        bool _upgradeable,
        string[] memory _functionSignatures
    ) external returns (uint256 specId);

    function getSpec(uint256 _specId) external view returns (LibTypes.ContractSpec memory);
}
