// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title GladiatorV8 - Tiered Mint Pricing + Max Supply
 * @notice Glory Protocol Agent NFT with progressive mint cost
 * @dev 5,000 max supply, 5 pricing tiers, 70% burn / 30% prize pool
 * 
 * Tier 1: #0-999    → 5,000 GLORY
 * Tier 2: #1000-1999 → 10,000 GLORY
 * Tier 3: #2000-2999 → 25,000 GLORY
 * Tier 4: #3000-3999 → 50,000 GLORY
 * Tier 5: #4000-4999 → 100,000 GLORY
 * 
 * 70% of mint cost → burned (sent to 0xdead)
 * 30% of mint cost → stays in contract (prize pool / treasury)
 */

interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function transfer(address recipient, uint256 amount) external returns (bool);
}

contract GladiatorV8 {
    string public name = "ArenaGladiatorV8";
    string public symbol = "AGNT";
    address public owner;
    address public arenaContract;
    
    IERC20 public gloryToken;
    uint256 public constant MAX_SUPPLY = 5000;
    uint256 public constant TIER_SIZE = 1000;
    address public constant BURN_ADDRESS = 0x000000000000000000000000000000000000dEaD;

    // Tier prices (in whole tokens, multiplied by 10**18 in getMintPrice)
    uint256[5] public tierPrices = [5000, 10000, 25000, 50000, 100000];

    struct AgentStats {
        string name;
        uint256 strength;
        uint256 agility;
        uint256 intelligence;
        uint256 level;
        uint256 exp;
        uint256 winCount;
        uint256 lossCount;
    }
    
    mapping(uint256 => AgentStats) public stats;
    mapping(uint256 => uint256) public cooldowns;
    mapping(uint256 => bool) public isLocked;
    mapping(bytes32 => bool) private _usedNames; // Prevent duplicate names

    // ERC721 Storage
    mapping(uint256 => address) private _owners;
    mapping(address => uint256) private _balances;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;
    uint256 public totalSupply = 0;

    // Prize pool tracking
    uint256 public totalBurned;
    uint256 public totalPrizePool;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    event StatsUpdated(uint256 indexed tokenId, uint256 level, uint256 exp);
    event AgentMinted(address indexed minter, uint256 indexed tokenId, uint256 price, uint256 tier);

    constructor(address _token) {
        owner = msg.sender;
        gloryToken = IERC20(_token);
    }

    modifier onlyOwner() { require(msg.sender == owner, "Not Owner"); _; }
    modifier onlyArena() { require(msg.sender == arenaContract, "Not Arena"); _; }

    function setArena(address _arena) external onlyOwner {
        arenaContract = _arena;
    }

    /// @notice Get current tier (0-4) based on totalSupply
    function getCurrentTier() public view returns (uint256) {
        if (totalSupply >= MAX_SUPPLY) return 4;
        return totalSupply / TIER_SIZE;
    }

    /// @notice Get mint price for the NEXT mint (in wei, 18 decimals)
    function getMintPrice() public view returns (uint256) {
        uint256 tier = getCurrentTier();
        return tierPrices[tier] * 10**18;
    }

    /// @notice For backward compat — returns current price
    function mintPrice() external view returns (uint256) {
        return getMintPrice();
    }

    /// @notice How many remain in current tier
    function currentTierRemaining() public view returns (uint256) {
        if (totalSupply >= MAX_SUPPLY) return 0;
        uint256 tier = getCurrentTier();
        uint256 tierEnd = (tier + 1) * TIER_SIZE;
        return tierEnd - totalSupply;
    }

    function mint() external {
        require(totalSupply < MAX_SUPPLY, "Max supply reached");
        
        uint256 price = getMintPrice();
        uint256 currentTier = getCurrentTier();
        
        // Collect payment
        require(gloryToken.transferFrom(msg.sender, address(this), price), "Payment failed");
        
        // 70% burn
        uint256 burnAmount = (price * 70) / 100;
        try gloryToken.transfer(BURN_ADDRESS, burnAmount) {
            totalBurned += burnAmount;
        } catch {}
        
        // 30% stays in contract as prize pool
        totalPrizePool += price - burnAmount;

        uint256 tokenId = totalSupply;
        _owners[tokenId] = msg.sender;
        _balances[msg.sender]++;
        totalSupply++;

        // Random Stats & Unique Name
        uint256 rand = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, tokenId)));
        string memory charName = _generateUniqueName(rand);

        stats[tokenId] = AgentStats({
            name: charName,
            strength: (rand % 10) + 1,
            agility: ((rand >> 8) % 10) + 1,
            intelligence: ((rand >> 16) % 10) + 1,
            level: 1,
            exp: 0,
            winCount: 0,
            lossCount: 0
        });

        emit Transfer(address(0), msg.sender, tokenId);
        emit AgentMinted(msg.sender, tokenId, price, currentTier);
    }

    // --- Prize Pool Withdrawal (for Arena rewards) ---
    function withdrawPrizePool(address to, uint256 amount) external onlyOwner {
        require(amount <= gloryToken.balanceOf(address(this)), "Insufficient balance");
        gloryToken.transfer(to, amount);
    }

    // --- Stats Management (Arena Only) ---
    function updateStats(uint256 tokenId, uint256 str, uint256 agi, uint256 intel, uint256 level, uint256 exp, uint256 wins, uint256 losses) external onlyArena {
        require(_owners[tokenId] != address(0), "Token DNE");
        stats[tokenId] = AgentStats(stats[tokenId].name, str, agi, intel, level, exp, wins, losses);
        emit StatsUpdated(tokenId, level, exp);
    }

    function setCooldown(uint256 tokenId, uint256 until) external onlyArena {
        cooldowns[tokenId] = until;
    }

    function setLocked(uint256 tokenId, bool locked) external onlyArena {
        isLocked[tokenId] = locked;
    }

    function getStats(uint256 tokenId) external view returns (AgentStats memory) {
        return stats[tokenId];
    }

    // --- ERC721 Core ---
    function ownerOf(uint256 tokenId) public view returns (address) {
        address o = _owners[tokenId];
        require(o != address(0), "Token DNE");
        return o;
    }

    function balanceOf(address a) public view returns (uint256) { return _balances[a]; }

    function approve(address to, uint256 tokenId) public {
        address o = ownerOf(tokenId);
        require(msg.sender == o || _operatorApprovals[o][msg.sender], "Not approved");
        _tokenApprovals[tokenId] = to;
        emit Approval(o, to, tokenId);
    }

    function setApprovalForAll(address operator, bool approved) public {
        _operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }

    function transferFrom(address from, address to, uint256 tokenId) public {
        require(ownerOf(tokenId) == from, "Not owner");
        require(!isLocked[tokenId], "Agent is in battle");
        require(msg.sender == from || _tokenApprovals[tokenId] == msg.sender || _operatorApprovals[from][msg.sender], "Not approved");
        _tokenApprovals[tokenId] = address(0);
        _balances[from]--;
        _balances[to]++;
        _owners[tokenId] = to;
        emit Transfer(from, to, tokenId);
    }

    // --- Token URI (On-chain SVG) ---
    function tokenURI(uint256 tokenId) public view returns (string memory) {
        require(_owners[tokenId] != address(0), "Token DNE");
        AgentStats memory s = stats[tokenId];
        
        string memory svg = string(abi.encodePacked(
            '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" style="background:#111">',
            '<rect width="400" height="400" fill="#111"/>',
            '<text x="200" y="180" text-anchor="middle" fill="#F0B90B" font-size="28" font-family="monospace">', s.name, '</text>',
            '<text x="200" y="240" text-anchor="middle" fill="#888" font-size="14" font-family="monospace">STR:', toString(s.strength), ' AGI:', toString(s.agility), ' INT:', toString(s.intelligence), '</text>',
            '<text x="200" y="280" text-anchor="middle" fill="#666" font-size="12" font-family="monospace">LVL:', toString(s.level), ' W:', toString(s.winCount), ' L:', toString(s.lossCount), '</text>',
            '</svg>'
        ));

        string memory json = string(abi.encodePacked(
            '{"name":"', s.name,
            '","description":"Glory Protocol Agent #', toString(tokenId),
            '","image":"data:image/svg+xml;base64,', encode(bytes(svg)),
            '","attributes":[{"trait_type":"Strength","value":', toString(s.strength),
            '},{"trait_type":"Agility","value":', toString(s.agility),
            '},{"trait_type":"Intelligence","value":', toString(s.intelligence),
            '},{"trait_type":"Level","value":', toString(s.level),
            '},{"trait_type":"Wins","value":', toString(s.winCount),
            '},{"trait_type":"Losses","value":', toString(s.lossCount),
            '}]}'
        ));

        return string(abi.encodePacked("data:application/json;base64,", encode(bytes(json))));
    }

    // --- Name Generation (Unique) ---
    function _generateUniqueName(uint256 seed) internal returns (string memory) {
        uint256 nonce = 0;
        while (true) {
            uint256 r = uint256(keccak256(abi.encodePacked(seed, nonce)));
            uint256 pIdx = r % 10;
            uint256 sIdx = (r >> 8) % 10;
            uint256 num = (r >> 16) % 1000;
            
            string memory prefix;
            if (pIdx == 0) prefix = "NEXUS";
            else if (pIdx == 1) prefix = "TITAN";
            else if (pIdx == 2) prefix = "OMEGA";
            else if (pIdx == 3) prefix = "ZERO";
            else if (pIdx == 4) prefix = "APEX";
            else if (pIdx == 5) prefix = "NOVA";
            else if (pIdx == 6) prefix = "BLAZE";
            else if (pIdx == 7) prefix = "STORM";
            else if (pIdx == 8) prefix = "GHOST";
            else prefix = "CYBER";

            string memory suffix;
            if (sIdx == 0) suffix = "X1";
            else if (sIdx == 1) suffix = "7A";
            else if (sIdx == 2) suffix = "99";
            else if (sIdx == 3) suffix = "V2";
            else if (sIdx == 4) suffix = "Z0";
            else if (sIdx == 5) suffix = "MK";
            else if (sIdx == 6) suffix = "SR";
            else if (sIdx == 7) suffix = "EX";
            else if (sIdx == 8) suffix = "GT";
            else suffix = "RX";

            string memory n = string(abi.encodePacked(prefix, "-", suffix, "-", toString(num)));
            bytes32 h = keccak256(bytes(n));
            if (!_usedNames[h]) {
                _usedNames[h] = true;
                return n;
            }
            nonce++;
        }
        revert("Name generation failed");
    }

    // --- Utils ---
    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) { digits++; temp /= 10; }
        bytes memory buffer = new bytes(digits);
        while (value != 0) { digits -= 1; buffer[digits] = bytes1(uint8(48 + uint256(value % 10))); value /= 10; }
        return string(buffer);
    }

    // Base64
    string internal constant TABLE = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    function encode(bytes memory data) internal pure returns (string memory) {
        if (data.length == 0) return "";
        string memory table = TABLE;
        uint256 encodedLen = 4 * ((data.length + 2) / 3);
        string memory result = new string(encodedLen + 32);
        assembly {
            mstore(result, encodedLen)
            let tablePtr := add(table, 1)
            let dataPtr := data
            let endPtr := add(dataPtr, mload(data))
            let resultPtr := add(result, 32)
            for {} lt(dataPtr, endPtr) {} {
                dataPtr := add(dataPtr, 3)
                let input := mload(dataPtr)
                mstore8(resultPtr, mload(add(tablePtr, and(shr(18, input), 0x3F))))
                resultPtr := add(resultPtr, 1)
                mstore8(resultPtr, mload(add(tablePtr, and(shr(12, input), 0x3F))))
                resultPtr := add(resultPtr, 1)
                mstore8(resultPtr, mload(add(tablePtr, and(shr(6, input), 0x3F))))
                resultPtr := add(resultPtr, 1)
                mstore8(resultPtr, mload(add(tablePtr, and(input, 0x3F))))
                resultPtr := add(resultPtr, 1)
            }
            switch mod(mload(data), 3)
            case 1 { mstore(sub(resultPtr, 2), shl(240, 0x3d3d)) }
            case 2 { mstore(sub(resultPtr, 1), shl(248, 0x3d)) }
        }
        return result;
    }

    function supportsInterface(bytes4 interfaceId) public pure returns (bool) {
        return interfaceId == 0x80ac58cd || interfaceId == 0x01ffc9a7;
    }
}
