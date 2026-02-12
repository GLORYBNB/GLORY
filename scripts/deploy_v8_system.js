const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Deploying Gladiator V8 (Tiered Pricing + Max Supply 5000)...");

    // 1. Compile NFT
    const nftSource = fs.readFileSync(path.resolve(__dirname, "../contracts/GladiatorV8_Flat.sol"), 'utf8');
    const nftInput = {
        language: 'Solidity',
        sources: { 'GladiatorV8_Flat.sol': { content: nftSource } },
        settings: { 
            viaIR: true,
            optimizer: { enabled: true, runs: 200 },
            outputSelection: { '*': { '*': ['*'] } } 
        }
    };
    const nftOutput = JSON.parse(solc.compile(JSON.stringify(nftInput)));
    
    if (nftOutput.errors) {
        nftOutput.errors.forEach(e => {
            if (e.severity === 'error') { console.error("❌", e.formattedMessage); }
            else { console.warn("⚠️", e.formattedMessage); }
        });
        if (nftOutput.errors.some(e => e.severity === 'error')) {
            throw new Error("Compilation Failed");
        }
    }
    
    const nftContract = nftOutput.contracts['GladiatorV8_Flat.sol']['GladiatorV8'];
    if (!nftContract) {
        console.log("Available contracts:", Object.keys(nftOutput.contracts['GladiatorV8_Flat.sol'] || {}));
        throw new Error("GladiatorV8 contract not found in compilation output");
    }

    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    const balance = await provider.getBalance(wallet.address);
    console.log("Deployer:", wallet.address);
    console.log("Balance:", ethers.formatEther(balance), "BNB");
    
    if (balance < ethers.parseEther("0.01")) {
        throw new Error("Insufficient BNB for deployment! Need at least 0.01 BNB.");
    }

    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    // 2. Deploy NFT
    const nftFactory = new ethers.ContractFactory(nftContract.abi, nftContract.evm.bytecode.object, wallet);
    console.log("Deploying GladiatorV8...");
    const nft = await nftFactory.deploy(GLORY_ADDRESS);
    await nft.waitForDeployment();
    const nftAddr = await nft.getAddress();
    console.log("✅ GladiatorV8:", nftAddr);

    // 3. Deploy Arena (reuse existing ArenaV7)
    const arenaSource = fs.readFileSync(path.resolve(__dirname, "../contracts/ArenaV7_Flat.sol"), 'utf8');
    const arenaInput = {
        language: 'Solidity',
        sources: { 'ArenaV7_Flat.sol': { content: arenaSource } },
        settings: { 
            optimizer: { enabled: true, runs: 200 },
            outputSelection: { '*': { '*': ['*'] } } 
        }
    };
    const arenaOutput = JSON.parse(solc.compile(JSON.stringify(arenaInput)));
    
    if (arenaOutput.errors && arenaOutput.errors.some(e => e.severity === 'error')) {
        console.error("Arena compilation errors:");
        arenaOutput.errors.filter(e => e.severity === 'error').forEach(e => console.error(e.formattedMessage));
        throw new Error("Arena Compilation Failed");
    }

    const arenaContract = arenaOutput.contracts['ArenaV7_Flat.sol']['ArenaV7'];
    const arenaFactory = new ethers.ContractFactory(arenaContract.abi, arenaContract.evm.bytecode.object, wallet);
    console.log("Deploying Arena...");
    const arena = await arenaFactory.deploy(nftAddr, GLORY_ADDRESS);
    await arena.waitForDeployment();
    const arenaAddr = await arena.getAddress();
    console.log("✅ Arena:", arenaAddr);

    // 4. Link NFT ↔ Arena
    console.log("Linking NFT → Arena...");
    await (await nft.setArena(arenaAddr)).wait();
    console.log("✅ Linked!");

    // 5. Summary
    console.log("\n========================================");
    console.log("🎉 DEPLOYMENT COMPLETE (V8 System)");
    console.log("========================================");
    console.log("GladiatorV8 (NFT):", nftAddr);
    console.log("Arena:", arenaAddr);
    console.log("GLORY Token:", GLORY_ADDRESS);
    console.log("Max Supply: 5,000");
    console.log("Tiers: 5K / 10K / 25K / 50K / 100K GLORY");
    console.log("Burn: 70% | Prize Pool: 30%");
    console.log("========================================");
    console.log("\n⚠️  TODO: Update CONTRACT_ADDRESS in mint.html & arena.html");
    console.log("⚠️  TODO: Update server.js with new contract addresses");
}

main().catch(e => {
    console.error("❌ Deployment failed:", e.message);
    process.exit(1);
});
