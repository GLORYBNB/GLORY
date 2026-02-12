const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Deploying Arena V6 (Linked to Gladiator V6)...");

    const sourcePath = path.resolve(__dirname, "../contracts/ArenaV2_Flat.sol");
    const source = fs.readFileSync(sourcePath, 'utf8');

    const input = {
        language: 'Solidity',
        sources: { 'ArenaV2_Flat.sol': { content: source } },
        settings: { outputSelection: { '*': { '*': ['*'] } } }
    };

    console.log("Compiling Arena...");
    const output = JSON.parse(solc.compile(JSON.stringify(input)));
    
    const contract = output.contracts['ArenaV2_Flat.sol']['ArenaV2'];
    const abi = contract.abi;
    const bytecode = contract.evm.bytecode.object;

    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    
    const NFT_ADDRESS = "0xca4AfB8680581aD3717b0C466c444E8eBcB9923E"; // Gladiator V6
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const factory = new ethers.ContractFactory(abi, bytecode, wallet);
    console.log("Sending deploy tx...");
    const deployedContract = await factory.deploy(NFT_ADDRESS, GLORY_ADDRESS);
    
    await deployedContract.waitForDeployment();
    
    const address = await deployedContract.getAddress();
    console.log("🎉 ARENA V6 DEPLOYED TO:", address);
}

main().catch(console.error);