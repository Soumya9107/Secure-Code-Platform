// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../libraries/LibTypes.sol";
import "./ContractSpecificationRegistry.sol";

/**
 * @title SolidityCodeGenerator
 * @notice Generates secure Solidity contract code from structured specifications.
 * @dev Uses a template-based approach to assemble safe code blocks.
 */
contract SolidityCodeGenerator {
    
    // --- State Variables ---

    ContractSpecificationRegistry public registry;

    // --- Events ---

    event ContractGenerated(uint256 indexed specId, string code);

    // --- Constructor ---

    constructor(address _registry) {
        registry = ContractSpecificationRegistry(_registry);
    }

    // --- Core Logic ---

    /**
     * @notice Generates the source code for a given specification ID.
     * @param _specId The ID of the spec to generate code for.
     */
    function generateContract(uint256 _specId) external returns (string memory) {
        LibTypes.ContractSpec memory spec = registry.getSpec(_specId);
        
        // Start building the contract
        string memory code = _buildHeader(spec.name);
        
        // Add imports and inheritance
        code = string.concat(code, _buildImports(spec));
        code = string.concat(code, _buildContractDeclaration(spec));
        
        // Add state variables
        code = string.concat(code, _buildStateVariables(spec));

        // Add constructor
        code = string.concat(code, _buildConstructor(spec));

         // Add standard functions
        code = string.concat(code, _buildFunctions(spec));

        // Close contract
        code = string.concat(code, "}\n");

        emit ContractGenerated(_specId, code);
        return code;
    }

    // --- Internal Builders ---

    function _buildHeader(string memory _name) internal pure returns (string memory) {
        return string.concat(
            "// SPDX-License-Identifier: MIT\n",
            "pragma solidity ^0.8.19;\n\n",
            "import \"@openzeppelin/contracts/access/Ownable.sol\";\n",
            "import \"@openzeppelin/contracts/security/ReentrancyGuard.sol\";\n\n"
        );
    }

    function _buildImports(LibTypes.ContractSpec memory spec) internal pure returns (string memory) {
         // Logic to add specific imports based on spec requirements
         return "";
    }

    function _buildContractDeclaration(LibTypes.ContractSpec memory spec) internal pure returns (string memory) {
        string memory decl = string.concat("contract ", spec.name, " is Ownable");
        
        if (spec.requiresReentrancyGuard) {
            decl = string.concat(decl, ", ReentrancyGuard");
        }

        return string.concat(decl, " {\n");
    }

    function _buildStateVariables(LibTypes.ContractSpec memory spec) internal pure returns (string memory) {
         return "    // State variables\n    uint256 public value;\n\n";
    }

    function _buildConstructor(LibTypes.ContractSpec memory spec) internal pure returns (string memory) {
        return "    constructor() Ownable() {\n    }\n\n";
    }

    function _buildFunctions(LibTypes.ContractSpec memory spec) internal pure returns (string memory) {
        string memory fns = "";

        // Example: Add a safe transfer function if spec implies value transfer (simplified)
        // In a real system, this would parse spec.functionSignatures and match to templates
        
        // Default safe function
        fns = string.concat(fns, 
            "    function setValue(uint256 _newValue) external onlyOwner {\n",
            "        value = _newValue;\n",
            "    }\n\n"
        );

        if (spec.requiresReentrancyGuard) {
             fns = string.concat(fns,
                "    function secureAction() external nonReentrant {\n",
                "        // Secure logic\n",
                "    }\n\n"
             );
        }

        return fns;
    }
}
