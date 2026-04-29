// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IElement} from "../interfaces/IElement.sol";

/// @title TraitCalculator — Derives human-readable traits from on-chain token state.
/// @dev Pure library — no storage reads. All inputs supplied by the caller.
library TraitCalculator {
    // ─── Constants ────────────────────────────────────────────────────────────

    uint256 private constant PASSIVE_EVOLUTION_PERIOD = 7 days;

    // ─── Public view helpers ──────────────────────────────────────────────────

    /// @notice Returns the element name for a given type index.
    function elementName(uint8 elementType) internal pure returns (string memory) {
        if (elementType == 0) return "Fire";
        if (elementType == 1) return "Water";
        if (elementType == 2) return "Earth";
        if (elementType == 3) return "Air";
        return "Ether";
    }

    /// @notice Returns the level title that matches the current level.
    function levelTitle(uint8 level) internal pure returns (string memory) {
        if (level == 1) return "Nascent";
        if (level == 2) return "Awakened";
        if (level == 3) return "Empowered";
        if (level == 4) return "Ascendant";
        return "Transcendent";
    }

    /// @notice Returns the visual rarity tier label.
    function rarityTier(uint8 level) internal pure returns (string memory) {
        if (level <= 1) return "Common";
        if (level == 2) return "Uncommon";
        if (level == 3) return "Rare";
        if (level == 4) return "Epic";
        return "Legendary";
    }

    /// @notice Primary hex colour for a given element.
    function primaryColor(uint8 elementType) internal pure returns (string memory) {
        if (elementType == 0) return "#FF4500"; // Fire   — orange-red
        if (elementType == 1) return "#0077BE"; // Water  — ocean blue
        if (elementType == 2) return "#3A7D44"; // Earth  — forest green
        if (elementType == 3) return "#A8C8E8"; // Air    — pale sky
        return "#9400D3";                        // Ether  — deep violet
    }

    /// @notice Secondary/accent hex colour for a given element.
    function secondaryColor(uint8 elementType) internal pure returns (string memory) {
        if (elementType == 0) return "#FFD700"; // Fire   — gold
        if (elementType == 1) return "#00BFFF"; // Water  — bright cyan
        if (elementType == 2) return "#8B4513"; // Earth  — saddle brown
        if (elementType == 3) return "#FFFFFF"; // Air    — white
        return "#EE82EE";                        // Ether  — violet
    }

    /// @notice Background dark hex colour (used in gradient start).
    function darkColor(uint8 elementType) internal pure returns (string memory) {
        if (elementType == 0) return "#1A0500"; // Fire
        if (elementType == 1) return "#001A33"; // Water
        if (elementType == 2) return "#0D1F0D"; // Earth
        if (elementType == 3) return "#0D1520"; // Air
        return "#0D001A";                        // Ether
    }

    /// @notice Element emoji symbol (used in metadata description).
    function elementSymbol(uint8 elementType) internal pure returns (string memory) {
        if (elementType == 0) return unicode"🔥";
        if (elementType == 1) return unicode"💧";
        if (elementType == 2) return unicode"🌿";
        if (elementType == 3) return unicode"💨";
        return unicode"✨";
    }

    /// @notice Returns the number of passive evolution ticks since lastEvolved.
    /// @dev Each tick = PASSIVE_EVOLUTION_PERIOD. Does NOT cap at max level.
    function passiveTicksSince(uint40 lastEvolved, uint256 currentTime)
        internal
        pure
        returns (uint256)
    {
        if (currentTime <= lastEvolved) return 0;
        unchecked {
            return (currentTime - lastEvolved) / PASSIVE_EVOLUTION_PERIOD;
        }
    }

    /// @notice Computes the effective (display) level — stored level + unclaimed passive ticks, capped at 5.
    function effectiveLevel(uint8 storedLevel, uint40 lastEvolved, uint256 currentTime)
        internal
        pure
        returns (uint8)
    {
        uint256 ticks = passiveTicksSince(lastEvolved, currentTime);
        uint256 computed = uint256(storedLevel) + ticks;
        return computed >= 5 ? 5 : uint8(computed);
    }

    /// @notice How many seconds until the next passive tick is available.
    function timeUntilPassiveTick(uint40 lastEvolved, uint256 currentTime)
        internal
        pure
        returns (uint256)
    {
        uint256 nextTick = lastEvolved + PASSIVE_EVOLUTION_PERIOD;
        return currentTime >= nextTick ? 0 : nextTick - currentTime;
    }

    /// @notice Deterministic pseudo-random value derived from seed + salt, 0–max-1.
    function pseudoRandom(bytes32 seed, bytes32 salt, uint256 max)
        internal
        pure
        returns (uint256)
    {
        return uint256(keccak256(abi.encodePacked(seed, salt))) % max;
    }

    /// @notice Build the JSON traits array for ERC721 metadata.
    function buildTraitsJSON(
        uint8 elementType,
        uint8 level,
        uint40 birthTimestamp,
        uint256 age
    ) internal pure returns (string memory) {
        return string.concat(
            '[',
            _trait("Element",    elementName(elementType), true),  ','  ,
            _trait("Level",      _uint2str(level),          false), ',' ,
            _trait("Stage",      levelTitle(level),         true),  ',' ,
            _trait("Rarity",     rarityTier(level),         true),  ',' ,
            _trait("Birth",      _uint2str(birthTimestamp), false), ',' ,
            _trait("Age (days)", _uint2str(age / 1 days),   false),
            ']'
        );
    }

    // ─── Internal helpers ─────────────────────────────────────────────────────

    function _trait(string memory traitType, string memory value, bool isString)
        private
        pure
        returns (string memory)
    {
        if (isString) {
            return string.concat(
                '{"trait_type":"', traitType, '","value":"', value, '"}'
            );
        }
        return string.concat(
            '{"trait_type":"', traitType, '","value":', value, '}'
        );
    }

    function _uint2str(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        unchecked {
            while (temp != 0) {
                ++digits;
                temp /= 10;
            }
        }
        bytes memory buffer = new bytes(digits);
        unchecked {
            while (value != 0) {
                buffer[--digits] = bytes1(uint8(48 + (value % 10)));
                value /= 10;
            }
        }
        return string(buffer);
    }
}
