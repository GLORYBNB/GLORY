// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract GladiatorV2 {
    string public name = "ArenaGladiator";
    string public symbol = "AGNT";
    address public owner;
    
    // Token ID -> Owner
    mapping(uint256 => address) private _owners;
    // Owner -> Balance
    mapping(address => uint256) private _balances;
    // Token ID -> Approved Address
    mapping(uint256 => address) private _tokenApprovals;
    // Owner -> Operator -> Approved
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    // Metadata & Stats
    struct AgentStats {
        uint256 strength;
        uint256 agility;
        uint256 intelligence;
        uint256 level;
        uint256 exp;
    }
    mapping(uint256 => AgentStats) public stats;
    mapping(uint256 => string) private _tokenURIs;

    uint256 public totalSupply = 0;
    
    // Config
    IERC20 public gloryToken;
    uint256 public mintPrice = 1000 * 10**18; 
    address public constant BURN_ADDRESS = 0x000000000000000000000000000000000000dEaD;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    event AgentMinted(uint256 indexed tokenId, address indexed owner, uint256 str, uint256 agi, uint256 intl);

    constructor(address _token) {
        owner = msg.sender;
        gloryToken = IERC20(_token);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    function mint() external {
        // 1. Payment
        require(gloryToken.transferFrom(msg.sender, address(this), mintPrice), "Payment failed");

        // 2. Burn 70%
        uint256 burnAmount = (mintPrice * 70) / 100;
        try gloryToken.transfer(BURN_ADDRESS, burnAmount) {} catch {}

        // 3. Mint
        uint256 tokenId = totalSupply;
        _owners[tokenId] = msg.sender;
        _balances[msg.sender]++;
        totalSupply++;

        // 4. Stats
        uint256 rand = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, tokenId)));
        stats[tokenId] = AgentStats({
            strength: (rand % 10) + 1,
            agility: ((rand >> 8) % 10) + 1,
            intelligence: ((rand >> 16) % 10) + 1,
            level: 1,
            exp: 0
        });

        // 5. URI (Simple base64)
        _tokenURIs[tokenId] = string(abi.encodePacked("data:application/json;base64,eyJkZXNjcmlwdGlvbiI6ICJHbGFkaWF0b3IgVjIiLCAibmFtZSI6ICJHbGFkaWF0b3IgIy", toString(tokenId), "\"}"));

        emit Transfer(address(0), msg.sender, tokenId);
        emit AgentMinted(tokenId, msg.sender, stats[tokenId].strength, stats[tokenId].agility, stats[tokenId].intelligence);
    }

    // ERC721 Minimal Implementation
    function balanceOf(address _owner) public view returns (uint256) { return _balances[_owner]; }
    function ownerOf(uint256 tokenId) public view returns (address) { return _owners[tokenId]; }
    function tokenURI(uint256 tokenId) public view returns (string memory) { return _tokenURIs[tokenId]; }
    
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

    // Withdraw
    function withdrawGlory() external onlyOwner {
        gloryToken.transfer(msg.sender, gloryToken.balanceOf(address(this)));
    }
    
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