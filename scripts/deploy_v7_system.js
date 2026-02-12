const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Deploying Gladiator V7 (Upgradeable Stats)...");

    // 1. Deploy NFT
    const nftSource = fs.readFileSync(path.resolve(__dirname, "../contracts/GladiatorV7_Flat.sol"), 'utf8');
    const nftInput = { language: 'Solidity', sources: { 'GladiatorV7_Flat.sol': { content: nftSource } }, settings: { outputSelection: { '*': { '*': ['*'] } } } };
    const nftOutput = JSON.parse(solc.compile(JSON.stringify(nftInput)));
    
    if (nftOutput.errors && nftOutput.errors.some(e => e.severity === 'error')) {
        console.error(nftOutput.errors);
        throw new Error("NFT Compilation Failed");
    }
    
    const nftContract = nftOutput.contracts['GladiatorV7_Flat.sol']['GladiatorV7'];
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const nftFactory = new ethers.ContractFactory(nftContract.abi, nftContract.evm.bytecode.object, wallet);
    console.log("Deploying NFT...");
    const nft = await nftFactory.deploy(GLORY_ADDRESS);
    await nft.waitForDeployment();
    const nftAddr = await nft.getAddress();
    console.log("✅ NFT V7:", nftAddr);

    // 2. Deploy Arena
    const arenaSource = fs.readFileSync(path.resolve(__dirname, "../contracts/ArenaV7_Flat.sol"), 'utf8');
    const arenaInput = { language: 'Solidity', sources: { 'ArenaV7_Flat.sol': { content: arenaSource } }, settings: { outputSelection: { '*': { '*': ['*'] } } } };
    const arenaOutput = JSON.parse(solc.compile(JSON.stringify(arenaInput)));
    
    if (arenaOutput.errors && arenaOutput.errors.some(e => e.severity === 'error')) {
        console.error(arenaOutput.errors);
        throw new Error("Arena Compilation Failed");
    }

    const arenaContract = arenaOutput.contracts['ArenaV7_Flat.sol']['ArenaV7'];
    const arenaFactory = new ethers.ContractFactory(arenaContract.abi, arenaContract.evm.bytecode.object, wallet);
    console.log("Deploying Arena...");
    const arena = await arenaFactory.deploy(nftAddr, GLORY_ADDRESS);
    await arena.waitForDeployment();
    const arenaAddr = await arena.getAddress();
    console.log("✅ Arena V7:", arenaAddr);

    // 3. Link
    console.log("Linking...");
    await (await nft.setArena(arenaAddr)).wait();
    console.log("🎉 LINKED! System Ready.");
}

main().catch(console.error);