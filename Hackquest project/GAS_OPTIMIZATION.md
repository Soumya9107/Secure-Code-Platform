# Gas Optimization Strategies

## 1. System-Level Optimizations

### On-Chain String Manipulation
Generating code via string concatenation in Solidity (`string.concat`) is expensive due to memory expansion.
**Optimization**:
- **Assembly `mstore`**: In a production version, we would use inline assembly to allocate memory once and copy bytes directly, avoiding the overhead of multiple string object creations.
- **Events over Storage**: The `SolidityCodeGenerator` emits the generated code as an event (`ContractGenerated`) rather than verifying it on-chain or storing it. This saves massive amounts of gas (20k gas vs millions).
- **Blob Storage (EIP-4844)**: For large contracts, we would post the source code as a "Blob" transaction and only store the version hash (KZG commitment) on-chain.

### Data Packing
- **`LibTypes.Severity` & `VulnCategory`**: These are enums (uint8). struct `VulnerabilityReport` can be packed.
- **Optimization**: We can pack `severity` (uint8), `category` (uint8), and `selector` (bytes4) into a single storage slot (shares < 32 bytes) to minimize SSTORE operations.

## 2. Generated Contract Optimizations (The "Product")
The `SolidityCodeGenerator` enforces patterns that save gas for the end-user:

### Custom Errors over Strings
- **Strategy**: Generated contracts use `error Unauthorized();` instead of `require(..., "User is not authorized");`.
- **Benefit**: Saves deployment cost (smaller bytecode) and runtime cost (no string parameters).

### Unchecked Math
- **Strategy**: For loop counters (e.g., `for (uint i; i < len; ++i)`), the generator outputs `unchecked { ++i; }`.
- **Benefit**: Skips 0.8.x overflow checks which are unnecessary for simple counters, saving gas per iteration.

### Immutable Variables
- **Strategy**: Constants like `owner` or config parameters are set as `immutable` where possible.
- **Benefit**: Reads from code section (cheap) instead of storage (expensive).

### Function Selector Ordering
- **Strategy**: The Generator can analyze `msg.sig` popularity and place most-used functions earlier in the method ID jump table (if using manual dispatch, or relying on compiler optimization).

## 3. Analyzer Efficiency
- **Early Reverts**: The `SolidityVulnerabilityAnalyzer` fails fast. If a critical check fails (e.g., invalid input length), it reverts immediately to save gas for the Auditor.
- **Batch Processing**: The `analyzeContract` function accepts an array `FunctionAuditData[]`, allowing an Auditor to submit 50 function traces in a single tx, amortizing the base transaction fee cost.
