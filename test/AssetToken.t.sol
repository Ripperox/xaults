// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {AssetToken} from "../src/AssetToken.sol";
import {AssetTokenV2} from "../src/AssetTokenV2.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

/**
 * @title AssetTokenTest
 * @notice Comprehensive test suite for AssetToken upgrade lifecycle
 * @dev Tests V1 deployment, minting, upgrade to V2, state persistence, and pause functionality
 */
contract AssetTokenTest is Test {
    AssetToken public implementationV1;
    AssetTokenV2 public implementationV2;
    ERC1967Proxy public proxy;
    AssetToken public tokenV1;
    AssetTokenV2 public tokenV2;

    address public admin = makeAddr("admin");
    address public user = makeAddr("user");
    address public minter = makeAddr("minter");

    uint256 public constant MAX_SUPPLY = 1_000_000 * 1e18; // 1M tokens with 18 decimals
    uint256 public constant MINT_AMOUNT = 100 * 1e18; // 100 tokens

    /// @notice Events to test
    event TokensMinted(address indexed to, uint256 amount, address indexed minter);
    event AdminActionPerformed(string action, address indexed admin);
    event ContractPaused(address indexed admin);
    event ContractUnpaused(address indexed admin);

    function setUp() public {
        // Deploy V1 implementation
        implementationV1 = new AssetToken();

        // Prepare initialization data
        bytes memory initData = abi.encodeWithSelector(
            AssetToken.initialize.selector,
            "Xaults Asset Token",
            "XAT",
            MAX_SUPPLY,
            admin
        );

        // Deploy proxy with V1 implementation
        proxy = new ERC1967Proxy(address(implementationV1), initData);

        // Create interface to interact with proxy as V1
        tokenV1 = AssetToken(address(proxy));
    }

    /*//////////////////////////////////////////////////////////////
                            V1 INITIALIZATION TESTS
    //////////////////////////////////////////////////////////////*/

    function test_V1_Initialization() public view {
        assertEq(tokenV1.name(), "Xaults Asset Token");
        assertEq(tokenV1.symbol(), "XAT");
        assertEq(tokenV1.maxSupply(), MAX_SUPPLY);
        assertEq(tokenV1.version(), "1.0.0");
        assertTrue(tokenV1.hasRole(tokenV1.DEFAULT_ADMIN_ROLE(), admin));
        assertTrue(tokenV1.hasRole(tokenV1.MINTER_ROLE(), admin));
    }

    function test_V1_CannotReinitialize() public {
        vm.expectRevert();
        tokenV1.initialize("New Name", "NEW", 1000, user);
    }

    /*//////////////////////////////////////////////////////////////
                            V1 MINTING TESTS
    //////////////////////////////////////////////////////////////*/

    function test_V1_MintTokens() public {
        vm.startPrank(admin);
        
        vm.expectEmit(true, true, true, true);
        emit TokensMinted(user, MINT_AMOUNT, admin);
        
        tokenV1.mint(user, MINT_AMOUNT);
        vm.stopPrank();

        assertEq(tokenV1.balanceOf(user), MINT_AMOUNT);
        assertEq(tokenV1.totalSupply(), MINT_AMOUNT);
    }

    function test_V1_MintToUser_BalanceIs100() public {
        // Setup: Mint 100 tokens to user
        vm.prank(admin);
        tokenV1.mint(user, 100 * 1e18);

        // State Check: Assert balanceOf is 100
        assertEq(tokenV1.balanceOf(user), 100 * 1e18);
    }

    function test_V1_GrantMinterRole() public {
        vm.startPrank(admin);
        tokenV1.grantRole(tokenV1.MINTER_ROLE(), minter);
        vm.stopPrank();

        assertTrue(tokenV1.hasRole(tokenV1.MINTER_ROLE(), minter));

        vm.prank(minter);
        tokenV1.mint(user, MINT_AMOUNT);

        assertEq(tokenV1.balanceOf(user), MINT_AMOUNT);
    }

    function test_V1_RevertMintWithoutRole() public {
        vm.prank(user);
        vm.expectRevert();
        tokenV1.mint(user, MINT_AMOUNT);
    }

    function test_V1_RevertMaxSupplyExceeded() public {
        vm.startPrank(admin);
        
        // Mint max supply
        tokenV1.mint(user, MAX_SUPPLY);
        
        // Try to mint 1 more token - should revert
        vm.expectRevert(AssetToken.MaxSupplyExceeded.selector);
        tokenV1.mint(user, 1);
        
        vm.stopPrank();
    }

    function test_V1_Transfer() public {
        address recipient = makeAddr("recipient");
        
        vm.prank(admin);
        tokenV1.mint(user, MINT_AMOUNT);

        vm.prank(user);
        tokenV1.transfer(recipient, 50 * 1e18);

        assertEq(tokenV1.balanceOf(user), 50 * 1e18);
        assertEq(tokenV1.balanceOf(recipient), 50 * 1e18);
    }

    /*//////////////////////////////////////////////////////////////
                            UPGRADE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_Upgrade_OnlyAdminCanUpgrade() public {
        implementationV2 = new AssetTokenV2();

        vm.prank(user);
        vm.expectRevert();
        tokenV1.upgradeToAndCall(address(implementationV2), "");
    }

    function test_Upgrade_ToV2() public {
        // Deploy V2 implementation
        implementationV2 = new AssetTokenV2();

        // Upgrade to V2
        vm.prank(admin);
        tokenV1.upgradeToAndCall(address(implementationV2), "");

        // Create interface to interact with proxy as V2
        tokenV2 = AssetTokenV2(address(proxy));

        // Verify version changed
        assertEq(tokenV2.version(), "2.0.0");
    }

    function test_Upgrade_StatePersistence() public {
        // Step 1: Mint tokens before upgrade
        vm.prank(admin);
        tokenV1.mint(user, 100 * 1e18);
        
        assertEq(tokenV1.balanceOf(user), 100 * 1e18);
        uint256 supplyBefore = tokenV1.totalSupply();

        // Step 2: Deploy V2 and upgrade
        implementationV2 = new AssetTokenV2();
        
        vm.prank(admin);
        tokenV1.upgradeToAndCall(address(implementationV2), "");

        tokenV2 = AssetTokenV2(address(proxy));

        // Step 3: Persistence Check - Assert balance is still 100
        assertEq(tokenV2.balanceOf(user), 100 * 1e18);
        assertEq(tokenV2.totalSupply(), supplyBefore);
        assertEq(tokenV2.name(), "Xaults Asset Token");
        assertEq(tokenV2.symbol(), "XAT");
        assertEq(tokenV2.maxSupply(), MAX_SUPPLY);
        assertTrue(tokenV2.hasRole(tokenV2.DEFAULT_ADMIN_ROLE(), admin));
        assertTrue(tokenV2.hasRole(tokenV2.MINTER_ROLE(), admin));
    }

    /*//////////////////////////////////////////////////////////////
                            V2 PAUSE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_V2_PauseTransfers() public {
        // Setup: Mint and upgrade
        vm.prank(admin);
        tokenV1.mint(user, 100 * 1e18);

        implementationV2 = new AssetTokenV2();
        vm.prank(admin);
        tokenV1.upgradeToAndCall(address(implementationV2), "");
        tokenV2 = AssetTokenV2(address(proxy));

        // Pause the contract
        vm.prank(admin);
        tokenV2.pause();

        // Verify transfers revert when paused
        vm.prank(user);
        vm.expectRevert();
        tokenV2.transfer(admin, 50 * 1e18);
    }

    function test_V2_UnpauseTransfers() public {
        // Setup: Mint, upgrade, and pause
        vm.prank(admin);
        tokenV1.mint(user, 100 * 1e18);

        implementationV2 = new AssetTokenV2();
        vm.prank(admin);
        tokenV1.upgradeToAndCall(address(implementationV2), "");
        tokenV2 = AssetTokenV2(address(proxy));

        vm.prank(admin);
        tokenV2.pause();

        // Unpause
        vm.prank(admin);
        tokenV2.unpause();

        // Transfers should work again
        vm.prank(user);
        tokenV2.transfer(admin, 50 * 1e18);

        assertEq(tokenV2.balanceOf(user), 50 * 1e18);
        assertEq(tokenV2.balanceOf(admin), 50 * 1e18);
    }

    function test_V2_OnlyAdminCanPause() public {
        implementationV2 = new AssetTokenV2();
        vm.prank(admin);
        tokenV1.upgradeToAndCall(address(implementationV2), "");
        tokenV2 = AssetTokenV2(address(proxy));

        vm.prank(user);
        vm.expectRevert();
        tokenV2.pause();
    }

    function test_V2_MintingStillWorks() public {
        implementationV2 = new AssetTokenV2();
        vm.prank(admin);
        tokenV1.upgradeToAndCall(address(implementationV2), "");
        tokenV2 = AssetTokenV2(address(proxy));

        vm.prank(admin);
        tokenV2.mint(user, MINT_AMOUNT);

        assertEq(tokenV2.balanceOf(user), MINT_AMOUNT);
    }

    function test_V2_MintingRevertsWhenPaused() public {
        implementationV2 = new AssetTokenV2();
        vm.prank(admin);
        tokenV1.upgradeToAndCall(address(implementationV2), "");
        tokenV2 = AssetTokenV2(address(proxy));

        vm.startPrank(admin);
        tokenV2.pause();

        vm.expectRevert();
        tokenV2.mint(user, MINT_AMOUNT);
        vm.stopPrank();
    }

    /*//////////////////////////////////////////////////////////////
                        COMPLETE UPGRADE LIFECYCLE TEST
    //////////////////////////////////////////////////////////////*/

    function test_CompleteUpgradeLifecycle() public {
        // 1. Setup: Deploy V1 via ERC1967Proxy. Initialize with 1M max supply.
        // (Already done in setUp)
        assertEq(tokenV1.maxSupply(), 1_000_000 * 1e18);

        // 2. State Check: Mint 100 tokens to a user. Assert balanceOf is 100.
        vm.prank(admin);
        tokenV1.mint(user, 100 * 1e18);
        assertEq(tokenV1.balanceOf(user), 100 * 1e18);

        // 3. Upgrade: Deploy AssetTokenV2 and execute upgrade
        implementationV2 = new AssetTokenV2();
        vm.prank(admin);
        tokenV1.upgradeToAndCall(address(implementationV2), "");
        tokenV2 = AssetTokenV2(address(proxy));

        // 4. Persistence Check: Assert the user's balance is still 100.
        assertEq(tokenV2.balanceOf(user), 100 * 1e18);

        // 5. New Logic Check: Call pause() on V2 and assert that transfers now revert.
        vm.prank(admin);
        tokenV2.pause();

        vm.prank(user);
        vm.expectRevert();
        tokenV2.transfer(admin, 50 * 1e18);

        console.log("Complete upgrade lifecycle test passed!");
    }
}
