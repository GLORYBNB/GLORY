// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title ArenaV8 - Updated Battle Economics
 * @notice 5,000 GLORY stake, 90% to winner, 10% burned
 * @dev Fair matchmaking handled server-side
 */

interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

interface IGladiator {
    function ownerOf(uint256 tokenId) external view returns (address);
    function setCooldown(uint256 tokenId, uint256 until) external;
    function setLocked(uint256 tokenId, bool locked) external;
}

contract ArenaV8 {
    address public owner;
    address public signerAddress;
    IGladiator public gladiatorNft;
    IERC20 public gloryToken;
    
    uint256 public constant STAKE_AMOUNT = 5000 * 10**18;
    uint256 public constant WINNER_PERCENT = 90;
    uint256 public constant BURN_PERCENT = 10;
    uint256 public constant COOLDOWN_TIME = 30 minutes;
    address public constant BURN_ADDRESS = 0x000000000000000000000000000000000000dEaD;

    // Tracking
    uint256 public totalBattles;
    uint256 public totalBurned;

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
    event BattleSettled(uint256 indexed battleId, address indexed player, bool isWin, uint256 reward, uint256 burned);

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
        
        gladiatorNft.setLocked(tokenId, true);

        uint256 battleId = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, tokenId)));
        
        battles[battleId] = Battle({
            player: msg.sender,
            tokenId: tokenId,
            stake: STAKE_AMOUNT,
            active: true,
            startTime: block.timestamp
        });

        totalBattles++;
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

        gladiatorNft.setLocked(b.tokenId, false);

        if (isWin) {
            // Total pool = 2 stakes (both players staked)
            uint256 totalPool = b.stake * 2;
            uint256 winnerReward = (totalPool * WINNER_PERCENT) / 100; // 90% = 9,000
            uint256 burnAmount = (totalPool * BURN_PERCENT) / 100;     // 10% = 1,000
            
            require(gloryToken.balanceOf(address(this)) >= winnerReward, "Arena Insolvent");
            gloryToken.transfer(msg.sender, winnerReward);
            
            // Burn 10%
            try gloryToken.transfer(BURN_ADDRESS, burnAmount) {
                totalBurned += burnAmount;
            } catch {}

            emit BattleSettled(battleId, msg.sender, true, winnerReward, burnAmount);
        } else {
            gladiatorNft.setCooldown(b.tokenId, block.timestamp + COOLDOWN_TIME);
            emit BattleSettled(battleId, msg.sender, false, 0, 0);
        }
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
