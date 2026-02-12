// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

contract GladiatorV2 is ERC721URIStorage, Ownable {
    using Counters for Counters.Counter;
    Counters.Counter private _tokenIds;

    IERC20 public gloryToken;
    uint256 public mintPrice = 1000 * 10**18; // 1000 GLORY
    address public constant BURN_ADDRESS = 0x000000000000000000000000000000000000dEaD;

    struct AgentStats {
        uint256 strength;
        uint256 agility;
        uint256 intelligence;
        uint256 level;
        uint256 exp;
    }

    mapping(uint256 => AgentStats) public stats;

    event AgentMinted(uint256 indexed tokenId, address indexed owner, uint256 strength, uint256 agility, uint256 intelligence);

    constructor(address _gloryTokenAddress) Ownable(msg.sender) ERC721("ArenaGladiator", "AGNT") {
        gloryToken = IERC20(_gloryTokenAddress);
    }

    function mint() external {
        // 1. Transfer Mint Price from User to Contract
        // User must Approve this contract first!
        bool success = gloryToken.transferFrom(msg.sender, address(this), mintPrice);
        require(success, "Payment failed: Approve GLORY first");

        // 2. Distribute Funds (70% Burn, 30% Keep)
        uint256 burnAmount = (mintPrice * 70) / 100;
        // Transfer to Dead (Burn)
        // Note: The contract itself is now the owner of these tokens, so it calls transfer
        try gloryToken.transfer(BURN_ADDRESS, burnAmount) {} catch {
            // If transfer fails (e.g. anti-bot logic), we keep it in contract to handle manually
        }
        
        // The remaining 30% stays in this contract address (Prize Pool)

        // 3. Mint NFT
        uint256 newItemId = _tokenIds.current();
        _mint(msg.sender, newItemId);
        
        // 4. Generate Stats (Pseudo-random)
        uint256 rand = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, newItemId)));
        stats[newItemId] = AgentStats({
            strength: (rand % 10) + 1,
            agility: ((rand >> 8) % 10) + 1,
            intelligence: ((rand >> 16) % 10) + 1,
            level: 1,
            exp: 0
        });

        // 5. Set Metadata (Dynamic based on ID)
        // We will set a base URI or dynamic JSON on frontend. For now, simple ID-based.
        _setTokenURI(newItemId, string(abi.encodePacked("data:application/json;base64,eyJkZXNjcmlwdGlvbiI6ICJHbGFkaWF0b3IgVjIiLCAibmFtZSI6ICJHbGFkaWF0b3IgIy", toString(newItemId), "\"}")));

        emit AgentMinted(newItemId, msg.sender, stats[newItemId].strength, stats[newItemId].agility, stats[newItemId].intelligence);

        _tokenIds.increment();
    }

    // Owner can withdraw the 30% Prize Pool (or emergency withdraw everything)
    function withdrawGlory() external onlyOwner {
        uint256 balance = gloryToken.balanceOf(address(this));
        require(balance > 0, "No GLORY to withdraw");
        gloryToken.transfer(msg.sender, balance);
    }

    function setMintPrice(uint256 _price) external onlyOwner {
        mintPrice = _price;
    }

    function getStats(uint256 tokenId) external view returns (AgentStats memory) {
        return stats[tokenId];
    }

    function totalSupply() external view returns (uint256) {
        return _tokenIds.current();
    }

    // Helper for string conversion
    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) { digits++; temp /= 10; }
        bytes memory buffer = new bytes(digits);
        while (value != 0) { digits -= 1; buffer[digits] = bytes1(uint8(48 + uint256(value % 10))); value /= 10; }
        return string(buffer);
    }
}