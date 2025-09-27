// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ZkSyncChainChecker} from "lib/foundry-devops/src/ZkSyncChainChecker.sol";
import {DeployMerkleAirdrop} from "script/DeployMerkleAirdrop.s.sol";
import {Test, console} from "forge-std/Test.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";
import {BagelToken} from "../src/BagelToken.sol";

// import {IERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MerkleAirdropTest is Test, ZkSyncChainChecker {
    MerkleAirdrop public airdrop;
    BagelToken public token;

    bytes32 public ROOT =
        0x25b98676491d1df9fde0d9d460c7d54944495652248852eaf982fde5d1fea839;
    uint256 public AMOUNT_TO_CLAIM = 25 * 1e18; // Example claim amount for the test user
    uint256 public AMOUNT_TO_SEND; // Total tokens to fund the airdrop contract

    address user;
    uint256 userPrivKey; // Private key for the test user

    address public gasPayer;

    // Merkle Proof for the test user
    // The structure (e.g., bytes32[2]) depends on your Merkle tree's depth
    // These specific values will be populated from your Merkle tree output
    bytes32 proofOne =
        0x875631ab70d5c9a1430b5a44e60c2c218f68a62a01a73b2e49d03f130b04b5c9;
    bytes32 proofTwo =
        0x0fb85f7b6df160de3a55fbbc3757e1166f70d574c0b5520e22040ad2b88d7a5d;
    bytes32[] public PROOF = [proofOne, proofTwo];

    function setUp() public {
        /**
         * It's worth noting that Foundry script functionalities, particularly for deployments, might have
         * limitations or behave differently on specialized Layer 2 environments like ZKsync, especially at
         * certain points in their development lifecycle.
         * The conditional logic (isZkSyncChain()) in the test setup serves as a practical workaround, allowing
         * the use of scripts for standard EVM environments while falling back to manual deployment methods for ZKsync.
         * If your project exclusively targets standard EVM-compatible chains, this conditional logic might not be necessary,
         * and the deployment script can be used directly in all test setups.
         */
        if (!isZkSyncChain()) {
            // Deploy with the script
            DeployMerkleAirdrop deployer = new DeployMerkleAirdrop();
            (airdrop, token) = deployer.deployMerkleAirdrop();
        } else {
            // Original manual deployment for ZKsync environments (or other specific cases)
            // 1. Deploy the ERC20 Token
            token = new BagelToken();

            // 3. Deploy the MerkleAirdrop Contract
            // Pass the Merkle ROOT and the address of the token contract.
            airdrop = new MerkleAirdrop(ROOT, token);

            // 4. Fund the Airdrop Contract (Critical Step!)
            // The airdrop contract needs tokens to distribute.
            // Let's assume our test airdrop is for 4 users, each claiming AMOUNT_TO_CLAIM.
            AMOUNT_TO_SEND = AMOUNT_TO_CLAIM * 4;

            // The test contract itself is the owner of the BagelToken by default upon deployment.
            address owner = address(this); // or token.owner() if explicitly set elsewhere
            // Mint tokens to the owner (the test contract).
            token.mint(owner, AMOUNT_TO_SEND);
            // Transfer the minted tokens to the airdrop contract.
            // Note the explicit cast of `airdrop` (contract instance) to `address`.
            token.transfer(address(airdrop), AMOUNT_TO_SEND);
        }

        // 2. Generate a Deterministic Test User
        // `makeAddrAndKey` creates a predictable address and private key.
        // This is crucial because we need to know the user's address *before*
        // generating the Merkle tree that includes them.
        (user, userPrivKey) = makeAddrAndKey("user");

        gasPayer = makeAddr("gasPayer");
    }

    function testUserCanClaim() public {
        uint256 startingBalance = token.balanceOf(user);

        // Get the message digest that the user needs to sign
        bytes32 digest = airdrop.getMessageDigest(user, AMOUNT_TO_CLAIM);

        // Sign the digest with the user's private key
        // vm.sign is a Foundry cheatcode that simulates signing
        // It returns the signature components (v, r, s)
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(userPrivKey, digest);

        // The gas payer calls the clain function with user's signature

        // `vm.prank(address)` sets `msg.sender` for the *next* external call only.
        vm.prank(gasPayer);

        // 3. Call the claim function on the airdrop contract
        airdrop.claim(user, AMOUNT_TO_CLAIM, PROOF, v, r, s);

        // 4. Get the user's ending token balance
        uint256 endingBalance = token.balanceOf(user);

        // For debugging, you can log the ending balance:
        console.log("User's Ending Balance: ", endingBalance);

        // 5. Assert that the balance increased by the expected claim amount
        assertEq(
            endingBalance - startingBalance,
            AMOUNT_TO_CLAIM,
            "User did not receive the correct amount of tokens"
        );
    }
}
