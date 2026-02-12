// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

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

contract ArenaV7 {
    address public owner;
    address public signerAddress;
    IGladiator public gladiatorNft;
    IERC20 public gloryToken;
    
    uint256 public constant STAKE_AMOUNT = 1000 * 10**18;
    uint256 public constant COOLDOWN_TIME = 1 hours;

    struct Battle {
        address player;
        uint256 tokenId;
        uint256 stake;
        bool active;
        uint256 startTime;
    }
    mapping(uint256 => Battle) public battles;
    mapping(uint256 => bool) public usedNonces;

    event BattleStarted(uint256 indexed battleId, address indexed player, uint256 tokenId);
    event BattleSettled(uint256 indexed battleId, address indexed player, bool isWin, uint256 reward);

    constructor(address _nftAddress, address _tokenAddress) {
        owner = msg.sender;
        signerAddress = msg.sender;
        gladiatorNft = IGladiator(_nftAddress);
        gloryToken = IERC20(_tokenAddress);
    }

    modifier onlyOwner() { require(msg.sender == owner, "Not Owner"); _; }

    function setSigner(address _signer) external onlyOwner {
        signerAddress = _signer;
    }

    function startBattle(uint256 tokenId) external returns (uint256) {
        require(gladiatorNft.ownerOf(tokenId) == msg.sender, "Not Owner");
        require(gloryToken.transferFrom(msg.sender, address(this), STAKE_AMOUNT), "Stake Failed");
        
        // Lock NFT
        gladiatorNft.setLocked(tokenId, true);

        // Use strict uint256 for battleId to avoid collisions
        uint256 battleId = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, tokenId)));
        
        battles[battleId] = Battle({
            player: msg.sender,
            tokenId: tokenId,
            stake: STAKE_AMOUNT,
            active: true,
            startTime: block.timestamp
        });

        emit BattleStarted(battleId, msg.sender, tokenId);
        return battleId;
    }

    function settleBattle(uint256 battleId, bool isWin, uint256 nonce, bytes memory signature) external {
        Battle storage b = battles[battleId];
        require(b.active, "Battle not active");
        require(msg.sender == b.player, "Not Player");
        require(!usedNonces[nonce], "Nonce Used");

        // Verify Signature
        bytes32 hash = keccak256(abi.encodePacked(battleId, isWin, nonce, msg.sender));
        bytes32 ethSignedHash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", hash));
        
        address recovered = recoverSigner(ethSignedHash, signature);
        require(recovered == signerAddress, "Invalid Signature");

        usedNonces[nonce] = true;
        b.active = false;

        // Unlock NFT
        gladiatorNft.setLocked(b.tokenId, false);

        if (isWin) {
            uint256 reward = b.stake * 2; 
            require(gloryToken.balanceOf(address(this)) >= reward, "Arena Insolvent");
            gloryToken.transfer(msg.sender, reward);
            gladiatorNft.updateBattleStats(b.tokenId, true);
        } else {
            gladiatorNft.setCooldown(b.tokenId, block.timestamp + COOLDOWN_TIME);
            gladiatorNft.updateBattleStats(b.tokenId, false);
        }

        emit BattleSettled(battleId, msg.sender, isWin, isWin ? b.stake * 2 : 0);
    }

    function recoverSigner(bytes32 hash, bytes memory signature) internal pure returns (address) {
        bytes32 r; bytes32 s; uint8 v;
        if (signature.length != 65) return address(0);
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
        if (v < 27) v += 27;
        return ecrecover(hash, v, r, s);
    }

    function withdraw() external onlyOwner {
        gloryToken.transfer(msg.sender, gloryToken.balanceOf(address(this)));
    }
}