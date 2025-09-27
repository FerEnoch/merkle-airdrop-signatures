// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";
import {BagelToken} from "../src/BagelToken.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DeployMerkleAirdrop is Script {
    // Update these values based on your Merkle tree generation
    bytes32 public merkleRoot =
        0xd5f94f7a3eb4ff5d6a4bb748bd63c0103f80bf4f2a97d79a4f108d2daaa8b030;
    BagelToken public bagelToken;

    uint256 private amountToTransfer = 4 * 25 * 1e18; // 4 users, 25 tokens each

    function deployMerkleAirdrop() public returns (MerkleAirdrop, BagelToken) {
        // Start broadcasting transactions
        vm.startBroadcast();

        // Deploy the BagelToken contract
        bagelToken = new BagelToken();

        address bagelTokenAddress = address(bagelToken);

        // Deploy the MerkleAirdrop contract
        MerkleAirdrop airdrop = new MerkleAirdrop(
            merkleRoot,
            IERC20(bagelTokenAddress)
        );

        // Mint tokens: these tokens are minted to token.owner().
        // Mint tokens to the deployer (owner of the token contract by default)
        // In the context of a script execution within vm.startBroadcast(), token.owner()
        // (the deployer of BagelToken) will be the address executing the script (the script deployer).
        // Send Bagel tokens -> Merkle Air Drop contract
        bagelToken.mint(bagelToken.owner(), amountToTransfer);

        bagelToken.transfer(address(airdrop), amountToTransfer);

        // Stop broadcasting transactions
        vm.stopBroadcast();

        // Log the deployed contract address
        console.log("MerkleAirdrop deployed at:", address(airdrop));

        return (airdrop, bagelToken);
    }

    function run() external returns (MerkleAirdrop, BagelToken) {
        return deployMerkleAirdrop();
    }
}
