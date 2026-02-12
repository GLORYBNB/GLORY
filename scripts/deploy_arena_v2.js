const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Deploying Arena V2 (Manual)...");

    // 1. Read Source
    const sourcePath = path.resolve(__dirname, "../contracts/ArenaV2_Flat.sol");
    const source = fs.readFileSync(sourcePath, 'utf8');

    const input = {
        language: 'Solidity',
        sources: { 'ArenaV2_Flat.sol': { content: source } },
        settings: { outputSelection: { '*': { '*': ['*'] } } }
    };

    console.log("Compiling...");
    const output = JSON.parse(solc.compile(JSON.stringify(input)));
    
    if (output.errors) {
        output.errors.forEach(err => console.error(err.formattedMessage));
        if (output.errors.some(e => e.severity === 'error')) throw new Error("Compilation Failed");
    }

    const contract = output.contracts['ArenaV2_Flat.sol']['ArenaV2'];
    const abi = contract.abi;
    const bytecode = contract.evm.bytecode.object;

    // 2. Deploy
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    
    const NFT_ADDRESS = "0x30e493B01135C4cbba504dEa04102710EE98314C"; // Gladiator V2
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const factory = new ethers.ContractFactory(abi, bytecode, wallet);
    console.log("Sending deploy tx...");
    const deployedContract = await factory.deploy(NFT_ADDRESS, GLORY_ADDRESS);
    
    await deployedContract.waitForDeployment();
    
    const address = await deployedContract.getAddress();
    console.log("🎉 ARENA V2 DEPLOYED TO:", address);
    
    // IMPORTANT: Set Signer to the new wallet logic (which is deployer by default, so we good)
}

main().catch(console.error);