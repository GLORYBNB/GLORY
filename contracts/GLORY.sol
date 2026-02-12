// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title GloryToken ($GLORY)
 * @dev Native utility token for Arena Protocol on BNB Chain.
 * Features:
 * - 1B Total Supply
 * - Burn mechanism for deflationary pressure during buff purchases
 * - Staking capability for Agent Tier upgrades
 */
contract GloryToken is ERC20, Ownable {
    mapping(address => bool) public isArenaContract;

    constructor() ERC20("Arena Glory", "GLORY") Ownable(msg.sender) {
        _mint(msg.sender, 1_000_000_000 * 10 ** decimals());
    }

    function setArenaContract(address _arena, bool _status) external onlyOwner {
        isArenaContract[_arena] = _status;
    }

    function burnFromArena(address account, uint256 amount) external {
        require(isArenaContract[msg.sender], "Only Arena contracts can burn");
        _burn(account, amount);
    }
}