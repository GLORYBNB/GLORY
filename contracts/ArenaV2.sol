// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

interface IGladiator {
    function ownerOf(uint256 tokenId) external view returns (address);
}

contract ArenaV2 is Ownable {
    using ECDSA for bytes32;

    IGladiator public gladiatorNft;
    IERC20 public gloryToken;
    address public signerAddress;

    // Nonce to prevent replay attacks
    mapping(uint256 => bool) public usedNonces;

    event BattleSettled(uint256 indexed tokenId, address indexed player, bool isWin, uint256 reward);

    constructor(address _nftAddress, address _tokenAddress) Ownable(msg.sender) {
        gladiatorNft = IGladiator(_nftAddress);
        gloryToken = IERC20(_tokenAddress);
        signerAddress = msg.sender; // Default to deployer
    }

    function setSigner(address _signer) external onlyOwner {
        signerAddress = _signer;
    }

    // Server signs the result, Player submits it on-chain to claim reward
    function settleBattle(
        uint256 tokenId, 
        bool isWin, 
        uint256 xpGained, 
        uint256 nonce, 
        bytes memory signature
    ) external {
        require(!usedNonces[nonce], "Nonce used");
        require(gladiatorNft.ownerOf(tokenId) == msg.sender, "Not owner of fighter");

        // Verify Signature
        bytes32 hash = keccak256(abi.encodePacked(tokenId, isWin, xpGained, nonce, msg.sender));
        bytes32 ethSignedHash = hash.toEthSignedMessageHash();
        require(ethSignedHash.recover(signature) == signerAddress, "Invalid signature");

        usedNonces[nonce] = true;

        uint256 reward = 0;
        if (isWin) {
            reward = 90 * 10**18; // 90 GLORY
            require(gloryToken.balanceOf(address(this)) >= reward, "Arena insolvent");
            gloryToken.transfer(msg.sender, reward);
        }

        // Logic for entry fee? 
        // If we want entry fee, we should transferFrom here.
        // But current design is: Free to play (gas only), win to earn.
        // Assuming we funded this contract with GLORY.

        emit BattleSettled(tokenId, msg.sender, isWin, reward);
    }

    // Admin can withdraw funds
    function withdraw() external onlyOwner {
        gloryToken.transfer(msg.sender, gloryToken.balanceOf(address(this)));
    }
}