// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {AssetToken} from "../src/AssetToken.sol";
import {AssetTokenV2} from "../src/AssetTokenV2.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

/**
 * @title DeployAssetToken
 * @notice Deployment script for AssetToken V1 with ERC1967 Proxy
 * @dev Deploys implementation, proxy, and initializes with admin
 */
contract DeployAssetToken is Script {
    // Deployment configuration
    string public constant TOKEN_NAME = "Xaults Asset Token";
    string public constant TOKEN_SYMBOL = "XAT";
    uint256 public constant MAX_SUPPLY = 1_000_000 * 1e18; // 1M tokens

    function run() external returns (address proxy, address implementation) {
        // Get deployer from environment or use default
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0));
        address admin = vm.envOr("ADMIN_ADDRESS", msg.sender);

        if (deployerPrivateKey != 0) {
            vm.startBroadcast(deployerPrivateKey);
        } else {
            vm.startBroadcast();
        }

        // Deploy V1 implementation
        AssetToken implementationContract = new AssetToken();
        console.log("V1 Implementation deployed at:", address(implementationContract));

        // Prepare initialization data
        bytes memory initData = abi.encodeWithSelector(
            AssetToken.initialize.selector,
            TOKEN_NAME,
            TOKEN_SYMBOL,
            MAX_SUPPLY,
            admin
        );

        // Deploy ERC1967Proxy pointing to V1 implementation
        ERC1967Proxy proxyContract = new ERC1967Proxy(
            address(implementationContract),
            initData
        );
        console.log("ERC1967Proxy deployed at:", address(proxyContract));
        console.log("Admin set to:", admin);

        // Verify deployment
        AssetToken token = AssetToken(address(proxyContract));
        console.log("Token Name:", token.name());
        console.log("Token Symbol:", token.symbol());
        console.log("Max Supply:", token.maxSupply());
        console.log("Version:", token.version());

        vm.stopBroadcast();

        return (address(proxyContract), address(implementationContract));
    }
}

/**
 * @title UpgradeToV2
 * @notice Upgrade script to upgrade AssetToken from V1 to V2
 * @dev Requires existing proxy address and admin private key
 */
contract UpgradeToV2 is Script {
    /**
     * @param proxyAddress The address of the ERC1967Proxy to upgrade
     */
    function run(address proxyAddress) external returns (address newImplementation) {
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0));

        if (deployerPrivateKey != 0) {
            vm.startBroadcast(deployerPrivateKey);
        } else {
            vm.startBroadcast();
        }

        console.log("Upgrading proxy at:", proxyAddress);

        // Deploy V2 implementation
        AssetTokenV2 implementationV2 = new AssetTokenV2();
        console.log("V2 Implementation deployed at:", address(implementationV2));

        // Create interface to proxy
        AssetToken proxy = AssetToken(proxyAddress);

        // Upgrade proxy to V2 (empty data means no initialization call)
        proxy.upgradeToAndCall(address(implementationV2), "");

        // Create V2 interface to verify
        AssetTokenV2 tokenV2 = AssetTokenV2(proxyAddress);
        console.log("Upgrade successful! Version:", tokenV2.version());

        // Note: initializeV2() is optional - PausableUpgradeable works without explicit init
        // If you want to explicitly initialize, uncomment the following:
        // tokenV2.initializeV2();

        vm.stopBroadcast();

        return address(implementationV2);
    }
}
