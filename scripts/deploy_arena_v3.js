const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Deploying Arena V3 (Linked to Gladiator V3)...");

    // 1. Read Source (Using V2 Flat as base)
    const sourcePath = path.resolve(__dirname, "../contracts/ArenaV2_Flat.sol");
    const source = fs.readFileSync(sourcePath, 'utf8');

    const input = {
        language: 'Solidity',
        sources: { 'ArenaV2_Flat.sol': { content: source } },
        settings: { outputSelection: { '*': { '*': ['*'] } } }
    };

    console.log("Compiling Arena...");
    const output = JSON.parse(solc.compile(JSON.stringify(input)));
    
    if (output.errors && output.errors.some(e => e.severity === 'error')) {
        throw new Error("Compilation Failed");
    }

    const contract = output.contracts['ArenaV2_Flat.sol']['ArenaV2'];
    const abi = contract.abi;
    const bytecode = contract.evm.bytecode.object;

    // 2. Deploy
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    
    const NFT_ADDRESS = "0x73ca1F07a3C9d2B4D798D8D04c8a6158a9b768DC"; // Gladiator V3
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const factory = new ethers.ContractFactory(abi, bytecode, wallet);
    console.log("Sending deploy tx...");
    const deployedContract = await factory.deploy(NFT_ADDRESS, GLORY_ADDRESS);
    
    await deployedContract.waitForDeployment();
    
    const address = await deployedContract.getAddress();
    console.log("🎉 ARENA V3 DEPLOYED TO:", address);
}

main().catch(console.error);