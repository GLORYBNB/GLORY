const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Deploying ArenaV8 (5K stake, 90/10 split)...");

    const source = fs.readFileSync(path.resolve(__dirname, "../contracts/ArenaV8_Flat.sol"), 'utf8');
    const input = {
        language: 'Solidity',
        sources: { 'ArenaV8_Flat.sol': { content: source } },
        settings: { optimizer: { enabled: true, runs: 200 }, outputSelection: { '*': { '*': ['*'] } } }
    };
    const output = JSON.parse(solc.compile(JSON.stringify(input)));
    
    if (output.errors) {
        output.errors.forEach(e => {
            if (e.severity === 'error') console.error("❌", e.formattedMessage);
            else console.warn("⚠️", e.formattedMessage);
        });
        if (output.errors.some(e => e.severity === 'error')) throw new Error("Compilation Failed");
    }
    
    const contract = output.contracts['ArenaV8_Flat.sol']['ArenaV8'];
    if (!contract) throw new Error("ArenaV8 not found");

    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed1.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    console.log("Deployer:", wallet.address);
    const balance = await provider.getBalance(wallet.address);
    console.log("Balance:", ethers.formatEther(balance), "BNB");

    const NFT_ADDRESS = "0x8219cEF6076671EF04AA9c33BBC63c52ab7312b5";
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const factory = new ethers.ContractFactory(contract.abi, contract.evm.bytecode.object, wallet);
    console.log("Deploying...");
    const arena = await factory.deploy(NFT_ADDRESS, GLORY_ADDRESS);
    await arena.waitForDeployment();
    const addr = await arena.getAddress();
    console.log("✅ ArenaV8:", addr);

    // Link NFT → new Arena
    console.log("Linking NFT → ArenaV8...");
    const nftAbi = ["function setArena(address _arena) external"];
    const nft = new ethers.Contract(NFT_ADDRESS, nftAbi, wallet);
    await (await nft.setArena(addr)).wait();
    console.log("✅ Linked!");

    console.log("\n========================================");
    console.log("🎉 ArenaV8 DEPLOYED");
    console.log("========================================");
    console.log("ArenaV8:", addr);
    console.log("NFT:", NFT_ADDRESS);
    console.log("Stake: 5,000 GLORY");
    console.log("Winner: 90% (9,000) | Burn: 10% (1,000)");
    console.log("========================================");
}

main().catch(e => { console.error("❌", e.message); process.exit(1); });
