// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transfer(address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
}

interface IGladiator {
    function ownerOf(uint256 tokenId) external view returns (address);
}

contract ArenaV2 {
    address public owner;
    address public signerAddress;
    IGladiator public gladiatorNft;
    IERC20 public gloryToken;
    mapping(uint256 => bool) public usedNonces;

    event BattleSettled(uint256 indexed tokenId, address indexed player, bool isWin, uint256 reward);

    constructor(address _nftAddress, address _tokenAddress) {
        owner = msg.sender;
        signerAddress = msg.sender;
        gladiatorNft = IGladiator(_nftAddress);
        gloryToken = IERC20(_tokenAddress);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    function setSigner(address _signer) external onlyOwner {
        signerAddress = _signer;
    }

    // Manual ecrecover helper
    function recoverSigner(bytes32 hash, bytes memory signature) internal pure returns (address) {
        require(signature.length == 65, "Invalid signature length");
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
        if (v < 27) v += 27;
        require(v == 27 || v == 28, "Invalid signature v");
        return ecrecover(hash, v, r, s);
    }

    function settleBattle(uint256 tokenId, bool isWin, uint256 xpGained, uint256 nonce, bytes memory signature) external {
        require(!usedNonces[nonce], "Nonce used");
        require(gladiatorNft.ownerOf(tokenId) == msg.sender, "Not owner");

        // Verify Signature
        bytes32 hash = keccak256(abi.encodePacked(tokenId, isWin, xpGained, nonce, msg.sender));
        bytes32 ethSignedHash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", hash));
        
        address recovered = recoverSigner(ethSignedHash, signature);
        require(recovered == signerAddress, "Invalid signature");

        usedNonces[nonce] = true;

        if (isWin) {
            uint256 reward = 90 * 10**18; 
            require(gloryToken.balanceOf(address(this)) >= reward, "Arena insolvent");
            gloryToken.transfer(msg.sender, reward);
        }

        emit BattleSettled(tokenId, msg.sender, isWin, isWin ? 90 * 10**18 : 0);
    }

    function withdraw() external onlyOwner {
        gloryToken.transfer(msg.sender, gloryToken.balanceOf(address(this)));
    }
}