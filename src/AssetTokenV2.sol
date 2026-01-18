// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AssetToken} from "./AssetToken.sol";
import {PausableUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/PausableUpgradeable.sol";

/**
 * @title AssetTokenV2
 * @author Xaults
 * @notice V2 implementation with pause functionality
 * @dev Extends V1 with pausable transfers
 * 
 * Storage Layout Safety:
 * - This contract inherits from AssetToken (V1) without modifying existing storage
 * - PausableUpgradeable adds its storage slot at the end (gap-safe)
 * - No storage slot reordering or removal from V1
 */
contract AssetTokenV2 is AssetToken, PausableUpgradeable {
    /// @notice Role identifier for accounts allowed to pause/unpause
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");

    /// @notice Emitted when the contract is paused
    event ContractPaused(address indexed admin);

    /// @notice Emitted when the contract is unpaused
    event ContractUnpaused(address indexed admin);

    /**
     * @notice Reinitializes the V2 contract
     * @dev Call this after upgrading to V2 to initialize pausable state
     */
    function initializeV2() public reinitializer(2) {
        __Pausable_init();
        // Admin already has DEFAULT_ADMIN_ROLE from V1
        // Grant PAUSER_ROLE to existing admin
        _grantRole(PAUSER_ROLE, msg.sender);
    }

    /**
     * @notice Pauses all token transfers
     * @dev Only callable by accounts with DEFAULT_ADMIN_ROLE
     */
    function pause() external onlyRole(DEFAULT_ADMIN_ROLE) {
        _pause();
        emit ContractPaused(msg.sender);
    }

    /**
     * @notice Unpauses all token transfers
     * @dev Only callable by accounts with DEFAULT_ADMIN_ROLE
     */
    function unpause() external onlyRole(DEFAULT_ADMIN_ROLE) {
        _unpause();
        emit ContractUnpaused(msg.sender);
    }

    /**
     * @notice Returns the version of the contract
     * @return The version string
     */
    function version() public pure override returns (string memory) {
        return "2.0.0";
    }

    /**
     * @notice Hook that is called before any transfer of tokens
     * @param from The address tokens are transferred from
     * @param to The address tokens are transferred to
     * @param value The amount of tokens transferred
     * @dev Prevents transfers when paused
     */
    function _update(
        address from,
        address to,
        uint256 value
    ) internal virtual override whenNotPaused {
        super._update(from, to, value);
    }
}
