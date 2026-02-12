// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function transfer(address recipient, uint256 amount) external returns (bool);
}

// Standard OpenZeppelin Base64
library Base64 {
    string internal constant _TABLE = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

    function encode(bytes memory data) internal pure returns (string memory) {
        if (data.length == 0) return "";

        string memory table = _TABLE;
        uint256 encodedLen = 4 * ((data.length + 2) / 3);
        string memory result = new string(encodedLen + 32);

        assembly {
            mstore(result, encodedLen)
            let tablePtr := add(table, 1)
            let dataPtr := data
            let resultPtr := add(result, 32)
            let endPtr := add(dataPtr, mload(data))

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
            case 1 {
                mstore8(sub(resultPtr, 1), 0x3d)
                mstore8(sub(resultPtr, 2), 0x3d)
            }
            case 2 {
                mstore8(sub(resultPtr, 1), 0x3d)
            }
        }

        return result;
    }
}

contract GladiatorV6 {
    string public name = "ArenaGladiatorV6";
    string public symbol = "AGNT";
    address public owner;
    
    // Config
    IERC20 public gloryToken;
    uint256 public mintPrice = 1000 * 10**18;
    address public constant BURN_ADDRESS = 0x000000000000000000000000000000000000dEaD;

    struct AgentStats {
        string name;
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
        require(gloryToken.transferFrom(msg.sender, address(this), mintPrice), "Payment failed");
        try gloryToken.transfer(BURN_ADDRESS, (mintPrice * 70) / 100) {} catch {}

        uint256 tokenId = totalSupply;
        _owners[tokenId] = msg.sender;
        _balances[msg.sender]++;
        totalSupply++;

        uint256 rand = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, tokenId)));
        string[5] memory prefixes = ["NEXUS", "TITAN", "OMEGA", "ZERO", "APEX"];
        string[5] memory suffixes = ["X1", "7A", "99", "V2", "Z0"];
        string memory charName = string(abi.encodePacked(prefixes[rand % 5], "-", suffixes[(rand >> 4) % 5], "-", toString(rand % 100)));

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

    function tokenURI(uint256 tokenId) public view returns (string memory) {
        AgentStats memory s = stats[tokenId];
        string memory image = string(abi.encodePacked("https://api.dicebear.com/9.x/bottts-neutral/svg?seed=", s.name));
        
        string memory json = string(abi.encodePacked(
            '{"name": "', s.name, '",',
            '"description": "Arena Gladiator V6",',
            '"image": "', image, '",',
            '"attributes": [',
                '{"trait_type": "Strength", "value": ', toString(s.strength), '},',
                '{"trait_type": "Agility", "value": ', toString(s.agility), '},',
                '{"trait_type": "Intelligence", "value": ', toString(s.intelligence), '}',
            ']}'
        ));

        return string(abi.encodePacked("data:application/json;base64,", Base64.encode(bytes(json))));
    }

    // ERC721
    function balanceOf(address _owner) public view returns (uint256) { return _balances[_owner]; }
    function ownerOf(uint256 tokenId) public view returns (address) { return _owners[tokenId]; }
    function approve(address to, uint256 tokenId) public { _tokenApprovals[tokenId] = to; emit Approval(ownerOf(tokenId), to, tokenId); }
    function getApproved(uint256 tokenId) public view returns (address) { return _tokenApprovals[tokenId]; }
    function setApprovalForAll(address operator, bool approved) public { _operatorApprovals[msg.sender][operator] = approved; emit ApprovalForAll(msg.sender, operator, approved); }
    function isApprovedForAll(address _owner, address operator) public view returns (bool) { return _operatorApprovals[_owner][operator]; }
    function transferFrom(address from, address to, uint256 tokenId) public {
        require(ownerOf(tokenId) == from, "Not owner");
        _owners[tokenId] = to;
        _balances[from]--;
        _balances[to]++;
        emit Transfer(from, to, tokenId);
    }
    function safeTransferFrom(address from, address to, uint256 tokenId) public { transferFrom(from, to, tokenId); }
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes memory) public { transferFrom(from, to, tokenId); }
    function getStats(uint256 tokenId) external view returns (AgentStats memory) { return stats[tokenId]; }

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