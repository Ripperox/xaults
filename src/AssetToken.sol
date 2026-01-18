// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20Upgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import {AccessControlUpgradeable} from "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

/**
 * @title AssetToken
 * @author Xaults
 * @notice V1 implementation of a tokenized financial asset
 * @dev UUPS upgradeable ERC-20 token with role-based access control
 */
contract AssetToken is Initializable, ERC20Upgradeable, AccessControlUpgradeable, UUPSUpgradeable {
    /// @notice Role identifier for accounts allowed to mint tokens
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    /// @notice Maximum supply cap for the token
    uint256 public maxSupply;

    /// @notice Custom error when minting would exceed max supply
    error MaxSupplyExceeded();

    /// @notice Emitted when tokens are minted
    event TokensMinted(address indexed to, uint256 amount, address indexed minter);

    /// @notice Emitted when an admin action is performed
    event AdminActionPerformed(string action, address indexed admin);

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    /**
     * @notice Initializes the token contract
     * @param name_ The name of the token
     * @param symbol_ The symbol of the token
     * @param maxSupply_ The maximum supply cap
     * @param admin The address to be granted admin and minter roles
     */
    function initialize(
        string memory name_,
        string memory symbol_,
        uint256 maxSupply_,
        address admin
    ) public initializer {
        __ERC20_init(name_, symbol_);
        __AccessControl_init();

        maxSupply = maxSupply_;

        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(MINTER_ROLE, admin);

        emit AdminActionPerformed("initialize", admin);
    }

    /**
     * @notice Mints tokens to a specified address
     * @param to The address to receive the minted tokens
     * @param amount The amount of tokens to mint
     * @dev Only callable by accounts with MINTER_ROLE
     */
    function mint(address to, uint256 amount) external onlyRole(MINTER_ROLE) {
        if (totalSupply() + amount > maxSupply) {
            revert MaxSupplyExceeded();
        }
        _mint(to, amount);
        emit TokensMinted(to, amount, msg.sender);
    }

    /**
     * @notice Returns the version of the contract
     * @return The version string
     */
    function version() public pure virtual returns (string memory) {
        return "1.0.0";
    }

    /**
     * @notice Authorizes an upgrade to a new implementation
     * @dev Only callable by accounts with DEFAULT_ADMIN_ROLE
     */
    function _authorizeUpgrade(address /* newImplementation */) internal override onlyRole(DEFAULT_ADMIN_ROLE) {
        emit AdminActionPerformed("upgrade", msg.sender);
    }
}
