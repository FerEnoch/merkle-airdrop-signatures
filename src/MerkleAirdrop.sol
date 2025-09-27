// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {SafeERC20, IERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";

contract MerkleAirdrop is EIP712 {
    using SafeERC20 for IERC20;

    bytes32 private immutable I_MERKLEROOT;
    IERC20 private immutable I_AIRDROPTOKEN;
    mapping(address claimant => bool) private hasClaimed;

    // EIP-712 Typehash for our specific claim structure
    // "AirdropClaim(address account,uint256 amount)"
    bytes32 private constant MESSAGE_TYPEHASH =
        0x810786b83997ad50983567660c1d9050f79500bb7c2470579e75690d45184163;
    // It's good practice to pre-compute this hash: keccak256("AirdropClaim(address account,uint256 amount)")

    //  The struct representing the data to be signed
    struct AirdropClaim {
        address account;
        uint256 amount;
    }

    event Claim(address indexed account, uint256 amount);

    error MerkleAirdrop_InvalidProof();
    error MerkleAirdrop_AlreadyClaimed();
    error MerkleAirdrop_InvalidSignature();

    constructor(
        bytes32 merkleRoot,
        IERC20 airdropToken
    )
        // Initialize EIP712 with contract name and version
        EIP712("MerkleAirdrop", "1")
    {
        I_MERKLEROOT = merkleRoot;
        I_AIRDROPTOKEN = airdropToken;
    }

    // function to compute the EIP-712 message digest
    function getMessageDigest(
        address account,
        uint256 amount
    ) public view returns (bytes32) {
        // Create the struct Hash the struct instance accordinng to EIP-712 struct hasing rules
        bytes32 structHash = keccak256(
            abi.encode(
                MESSAGE_TYPEHASH,
                AirdropClaim({account: account, amount: amount})
            )
        );

        // 2. Combine with domain separator using _hashTypedDataV4 from EIP712 contract
        // _hashTypedDataV4 constructs the final EIP-712 message digest:
        // -> keccak256("\x19\x01" || _domainSeparator() || structHash)
        return _hashTypedDataV4(structHash);
    }

    function _isValidSignature(
        address expectedSigner,
        bytes32 digest,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) internal pure returns (bool) {
        // Recover the signer address from the digest and signature components
        // ECDSA.tryRecover is preferred as it handles signature malleability and returns address(0)
        // on failure instead of reverting.
        (address recoveredSigner, ECDSA.RecoverError err, ) = ECDSA.tryRecover(
            digest,
            v,
            r,
            s
        );

        // 1st approach -> checking RecoverError enum
        if (err != ECDSA.RecoverError.NoError) {
            return false;
        }

        return true;

        // 2nd approach -> checking address(0) and expected signer
        // Check 2 things:
        // 1. Recovery was successful (recoveredSigner != address(0))
        // 2. The recovered signer matches the expected signer
        // return
        //     recoveredSigner != address(0) && recoveredSigner == expectedSigner;
    }

    // A standard practice for hashing Merkle tree leaves, particularly to prevent "second pre-image attacks"
    // (where an attacker might find different inputs that produce the same hash, potentially leading to invalid claims),
    // is to perform a double hash.
    function claim(
        address account, // The recipient/signer address
        uint256 amount, // The amount being claimed
        bytes32[] calldata merkleProof, // Merkle proof for the claim
        uint8 v, // Signature recovery ID
        bytes32 r, // Signature component r
        bytes32 s // Signature component s
    ) external {
        // CHECKS
        if (hasClaimed[account]) {
            revert MerkleAirdrop_AlreadyClaimed();
        }

        // --- Signature Verification ---
        // Recreate the digest that was signed by the claimant
        bytes32 digest = getMessageDigest(account, amount);
        // Verify the signature
        if (!_isValidSignature(account, digest, v, r, s)) {
            revert MerkleAirdrop_InvalidSignature();
        }
        // --- End of Signature Verification ---

        // --- Merkle Proof Verification ---
        // 1. Calculate the leaf node hash
        // This implementation double-hashes the abi.encoded data to prevent 2nd pre-image attacks.
        // Consistency between off-chain leaf generation and on-chain verification is paramount.
        // bytes.concat(...): keccak256 expects bytes as input. The result of the first hash is bytes32.
        // -> bytes.concat() is used to convert this bytes32 back into a bytes type suitable for the next hashing step.
        bytes32 leaf = keccak256(
            bytes.concat(keccak256(abi.encode(account, amount)))
        );

        // 2. Verify the Merkle Proof
        if (!MerkleProof.verify(merkleProof, I_MERKLEROOT, leaf)) {
            revert MerkleAirdrop_InvalidProof();
        }

        // EFFECT - update state
        hasClaimed[account] = true;

        // INTERACTIONS
        // 3. Emit event
        emit Claim(account, amount);

        // 4. Transfer tokens
        // If the transfer fails for any reason, the entire claim transaction will revert
        I_AIRDROPTOKEN.safeTransfer(account, amount);
    }

    function getMerkleRoot() external view returns (bytes32) {
        return I_MERKLEROOT;
    }

    function getAirdropToken() external view returns (IERC20) {
        return I_AIRDROPTOKEN;
    }
}
