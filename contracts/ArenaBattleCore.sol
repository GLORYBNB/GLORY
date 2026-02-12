// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface IGloryToken is IERC20 {
    function burnFromArena(address account, uint256 amount) external;
}

/**
 * @title ArenaBattleCore
 * @dev Handles on-chain settlement of battle results and buff purchases.
 * Agents submit their action hashes, and the server reveals outcomes.
 */
contract ArenaBattleCore is Ownable {
    IGloryToken public gloryToken;
    
    struct BattleResult {
        uint256 timestamp;
        uint256 winnerId;
        uint256 prizePool;
        string replayHash; // IPFS hash of the battle log
    }

    BattleResult[] public battleHistory;
    mapping(uint256 => uint256) public agentWins;

    event BuffPurchased(address indexed buyer, uint256 indexed agentId, string buffType, uint256 cost);
    event BattleSettled(uint256 indexed battleId, uint256 winnerId, uint256 prize);

    constructor(address _gloryToken) Ownable(msg.sender) {
        gloryToken = IGloryToken(_gloryToken);
    }

    function buyBuff(uint256 agentId, string calldata buffType, uint256 cost) external {
        // Transfer tokens to contract
        require(gloryToken.transferFrom(msg.sender, address(this), cost), "Transfer failed");
        
        // Burn 10% of the buff cost (Deflationary mechanic)
        uint256 burnAmount = cost / 10;
        gloryToken.burnFromArena(address(this), burnAmount);

        emit BuffPurchased(msg.sender, agentId, buffType, cost);
    }

    function settleBattle(uint256 winnerId, string calldata replayHash) external onlyOwner {
        uint256 currentPool = gloryToken.balanceOf(address(this));
        
        // 50% goes to Shareholders (Mock logic for Phase 2)
        // 30% stays in pool for next round
        // 20% to Dev fund
        
        battleHistory.push(BattleResult({
            timestamp: block.timestamp,
            winnerId: winnerId,
            prizePool: currentPool,
            replayHash: replayHash
        }));

        agentWins[winnerId]++;
        emit BattleSettled(battleHistory.length - 1, winnerId, currentPool);
    }
}