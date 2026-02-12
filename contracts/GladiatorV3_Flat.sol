// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function transfer(address recipient, uint256 amount) external returns (bool);
}

contract GladiatorV3 {
    string public name = "ArenaGladiatorV3";
    string public symbol = "AGNT";
    address public owner;
    
    // Config
    IERC20 public gloryToken;
    uint256 public mintPrice = 1000 * 10**18;
    address public constant BURN_ADDRESS = 0x000000000000000000000000000000000000dEaD;

    // Token Data
    struct AgentStats {
        string name;       // "NEXUS-7A"
        uint256 strength;
        uint256 agility;
        uint256 intelligence;
        uint256 level;
        uint256 exp;
    }
    mapping(uint256 => AgentStats) public stats;
    mapping(uint256 => address) private _owners;
    mapping(address => uint256) private _balances;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;
    
    uint256 public totalSupply = 0;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    event AgentMinted(uint256 indexed tokenId, string name, uint256 str, uint256 agi, uint256 intl);

    constructor(address _token) {
        owner = msg.sender;
        gloryToken = IERC20(_token);
    }

    function mint() external {
        // 1. Payment
        require(gloryToken.transferFrom(msg.sender, address(this), mintPrice), "Payment failed");
        uint256 burnAmount = (mintPrice * 70) / 100;
        try gloryToken.transfer(BURN_ADDRESS, burnAmount) {} catch {}

        // 2. Mint Logic
        uint256 tokenId = totalSupply;
        _owners[tokenId] = msg.sender;
        _balances[msg.sender]++;
        totalSupply++;

        // 3. Random Stats & Name
        uint256 rand = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, tokenId)));
        
        string[5] memory prefixes = ["NEXUS", "TITAN", "OMEGA", "ZERO", "APEX"];
        string[5] memory suffixes = ["X1", "7A", "99", "V2", "Z0"];
        string memory charName = string(abi.encodePacked(
            prefixes[rand % 5], "-", suffixes[(rand >> 4) % 5], "-", toString(rand % 100)
        ));

        stats[tokenId] = AgentStats({
            name: charName,
            strength: (rand % 10) + 1,
            agility: ((rand >> 8) % 10) + 1,
            intelligence: ((rand >> 16) % 10) + 1,
            level: 1,
            exp: 0
        });

        emit Transfer(address(0), msg.sender, tokenId);
        emit AgentMinted(tokenId, charName, stats[tokenId].strength, stats[tokenId].agility, stats[tokenId].intelligence);
    }

    // Token URI with Dynamic Image (DiceBear)
    function tokenURI(uint256 tokenId) public view returns (string memory) {
        AgentStats memory s = stats[tokenId];
        
        string memory image = string(abi.encodePacked("https://api.dicebear.com/9.x/bottts-neutral/svg?seed=", s.name));
        
        string memory json = string(abi.encodePacked(
            '{"name": "', s.name, '",',
            '"description": "Arena Gladiator V3 - A fully autonomous battle unit.",',
            '"image": "', image, '",',
            '"attributes": [',
                '{"trait_type": "Strength", "value": ', toString(s.strength), '},',
                '{"trait_type": "Agility", "value": ', toString(s.agility), '},',
                '{"trait_type": "Intelligence", "value": ', toString(s.intelligence), '}',
            ']}'
        ));

        return string(abi.encodePacked("data:application/json;base64,", encodeBase64(bytes(json))));
    }

    // --- ERC721 Standard ---
    function balanceOf(address _owner) public view returns (uint256) { return _balances[_owner]; }
    function ownerOf(uint256 tokenId) public view returns (address) { return _owners[tokenId]; }
    
    function approve(address to, uint256 tokenId) public {
        address _owner = ownerOf(tokenId);
        require(msg.sender == _owner || isApprovedForAll(_owner, msg.sender), "Not authorized");
        _tokenApprovals[tokenId] = to;
        emit Approval(_owner, to, tokenId);
    }
    
    function getApproved(uint256 tokenId) public view returns (address) { return _tokenApprovals[tokenId]; }
    
    function setApprovalForAll(address operator, bool approved) public {
        _operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }
    
    function isApprovedForAll(address _owner, address operator) public view returns (bool) { return _operatorApprovals[_owner][operator]; }

    function transferFrom(address from, address to, uint256 tokenId) public {
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not authorized");
        _transfer(from, to, tokenId);
    }

    function safeTransferFrom(address from, address to, uint256 tokenId) public { transferFrom(from, to, tokenId); }
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes memory) public { transferFrom(from, to, tokenId); }

    function _transfer(address from, address to, uint256 tokenId) internal {
        require(ownerOf(tokenId) == from, "Not owner");
        require(to != address(0), "Zero address");
        _tokenApprovals[tokenId] = address(0);
        _balances[from]--;
        _balances[to]++;
        _owners[tokenId] = to;
        emit Transfer(from, to, tokenId);
    }

    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view returns (bool) {
        address _owner = ownerOf(tokenId);
        return (spender == _owner || getApproved(tokenId) == spender || isApprovedForAll(_owner, spender));
    }
    
    function getStats(uint256 tokenId) external view returns (AgentStats memory) { return stats[tokenId]; }

    // Helpers
    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) { digits++; temp /= 10; }
        bytes memory buffer = new bytes(digits);
        while (value != 0) { digits -= 1; buffer[digits] = bytes1(uint8(48 + uint256(value % 10))); value /= 10; }
        return string(buffer);
    }

    function encodeBase64(bytes memory data) internal pure returns (string memory) {
        string memory table = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
        uint256 len = data.length;
        if (len == 0) return "";
        uint256 encodedLen = 4 * ((len + 2) / 3);
        bytes memory result = new bytes(encodedLen);
        assembly {
            let tablePtr := add(table, 1)
            let resultPtr := add(result, 32)
            for { let i := 0 } lt(i, len) { i := add(i, 3) } {
                let input := and(mload(add(add(data, 32), i)), 0xFFFFFF0000000000000000000000000000000000000000000000000000000000)
                let out := mload(add(tablePtr, and(shr(18, input), 0x3F)))
                out := shl(8, out)
                out := add(out, and(mload(add(tablePtr, and(shr(12, input), 0x3F))), 0xFF))
                out := shl(8, out)
                out := add(out, and(mload(add(tablePtr, and(shr(6, input), 0x3F))), 0xFF))
                out := shl(8, out)
                out := add(out, and(mload(add(tablePtr, and(input, 0x3F))), 0xFF))
                out := shl(232, out)
                mstore(add(resultPtr, add(div(i, 3), 0)), out)
            }
        }
        return string(result);
    }
}