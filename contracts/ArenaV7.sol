// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

interface IGladiator {
    function ownerOf(uint256 tokenId) external view returns (address);
    function updateBattleStats(uint256 tokenId, bool isWin) external;
    function setCooldown(uint256 tokenId, uint256 until) external;
    function setLocked(uint256 tokenId, bool locked) external;
}

contract ArenaV7 is Ownable {
    using ECDSA for bytes32;

    IGladiator public gladiatorNft;
    IERC20 public gloryToken;
    address public signerAddress;

    // Game Config
    uint256 public constant STAKE_AMOUNT = 1000 * 10**18;
    uint256 public constant COOLDOWN_TIME = 1 hours;

    // Battle State
    struct Battle {
        address player;
        uint256 tokenId;
        uint256 stake;
        bool active;
        uint256 startTime;
    }
    mapping(uint256 => Battle) public battles; // BattleId -> Battle
    mapping(uint256 => bool) public usedNonces;

    event BattleStarted(uint256 indexed battleId, address indexed player, uint256 tokenId);
    event BattleSettled(uint256 indexed battleId, address indexed player, bool isWin, uint256 reward);

    constructor(address _nftAddress, address _tokenAddress) Ownable(msg.sender) {
        gladiatorNft = IGladiator(_nftAddress);
        gloryToken = IERC20(_tokenAddress);
        signerAddress = msg.sender;
    }

    function setSigner(address _signer) external onlyOwner {
        signerAddress = _signer;
    }

    // 1. Start Battle (Stake 1000 GLORY)
    function startBattle(uint256 tokenId) external {
        require(gladiatorNft.ownerOf(tokenId) == msg.sender, "Not Owner");
        
        // Stake
        require(gloryToken.transferFrom(msg.sender, address(this), STAKE_AMOUNT), "Stake Failed");
        
        // Lock NFT
        gladiatorNft.setLocked(tokenId, true);

        // Record
        uint256 battleId = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, tokenId)));
        battles[battleId] = Battle({
            player: msg.sender,
            tokenId: tokenId,
            stake: STAKE_AMOUNT,
            active: true,
            startTime: block.timestamp
        });

        emit BattleStarted(battleId, msg.sender, tokenId);
    }

    // 2. Settle Battle (Server Signed Result)
    function settleBattle(
        uint256 battleId, 
        bool isWin, 
        uint256 nonce, 
        bytes memory signature
    ) external {
        Battle storage b = battles[battleId];
        require(b.active, "Battle not active");
        require(msg.sender == b.player, "Not Player");
        require(!usedNonces[nonce], "Nonce Used");

        // Verify Signature
        bytes32 hash = keccak256(abi.encodePacked(battleId, isWin, nonce, msg.sender));
        bytes32 ethSignedHash = hash.toEthSignedMessageHash();
        require(ethSignedHash.recover(signature) == signerAddress, "Invalid Signature");

        usedNonces[nonce] = true;
        b.active = false;

        // Unlock NFT
        gladiatorNft.setLocked(b.tokenId, false);

        if (isWin) {
            // WIN: Return Stake + Reward (Another 1000 from Pool)
            // Total 2000 back to user
            uint256 reward = b.stake * 2; 
            require(gloryToken.balanceOf(address(this)) >= reward, "Arena Insolvent");
            gloryToken.transfer(msg.sender, reward);
            
            // Level Up
            gladiatorNft.updateBattleStats(b.tokenId, true);
        } else {
            // LOSE: Stake Lost (Stays in contract as Prize Pool)
            // Cooldown
            gladiatorNft.setCooldown(b.tokenId, block.timestamp + COOLDOWN_TIME);
            
            // Record Loss
            gladiatorNft.updateBattleStats(b.tokenId, false);
        }

        emit BattleSettled(battleId, msg.sender, isWin, isWin ? b.stake * 2 : 0);
    }

    // Admin
    function withdraw() external onlyOwner {
        gloryToken.transfer(msg.sender, gloryToken.balanceOf(address(this)));
    }
}