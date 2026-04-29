// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title IElement — Interface for the Evolving Elements NFT
interface IElement {
    // ─── Types ────────────────────────────────────────────────────────────────

    /// @notice The five primordial elements. Stored as uint8 (0-4).
    enum ElementType {
        Fire,   // 0
        Water,  // 1
        Earth,  // 2
        Air,    // 3
        Ether   // 4
    }

    /// @notice Core on-chain state for each NFT — packed into two storage slots.
    struct ElementData {
        uint8  elementType;       // slot 0 byte 0  — ElementType enum value
        uint8  level;             // slot 0 byte 1  — 1-5
        uint40 birthTimestamp;    // slot 0 bytes 2-6
        uint40 lastEvolved;       // slot 0 bytes 7-11
        bytes32 randomnessSeed;   // slot 1         — visual entropy
    }

    // ─── Events ───────────────────────────────────────────────────────────────

    /// @notice Emitted when a token evolves (level increases).
    event Evolved(uint256 indexed tokenId, uint8 fromLevel, uint8 toLevel);

    /// @notice Emitted on every successful mint.
    event Minted(uint256 indexed tokenId, address indexed to, ElementType elementType);

    // ─── Custom Errors ────────────────────────────────────────────────────────

    error NotTokenOwner(uint256 tokenId, address caller);
    error MaxLevelReached(uint256 tokenId);
    error EvolutionOnCooldown(uint256 tokenId, uint256 nextEvolutionAt);
    error InsufficientPayment(uint256 sent, uint256 required);
    error MaxSupplyReached();
    error InvalidMerkleProof();
    error AllowlistAlreadyClaimed(address account);
    error NonexistentToken(uint256 tokenId);
    error InvalidElementType(uint8 provided);
    error WithdrawFailed();
    error ZeroAddress();
}
