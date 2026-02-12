const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Deploying Arena V5 (Linked to Gladiator V5)...");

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
    
    const NFT_ADDRESS = "0xd9d6775d7B03840379ebd88d0940572e16078adB"; // Gladiator V5
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const factory = new ethers.ContractFactory(abi, bytecode, wallet);
    console.log("Sending deploy tx...");
    const deployedContract = await factory.deploy(NFT_ADDRESS, GLORY_ADDRESS);
    
    await deployedContract.waitForDeployment();
    
    const address = await deployedContract.getAddress();
    console.log("🎉 ARENA V5 DEPLOYED TO:", address);
}

main().catch(console.error);