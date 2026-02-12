const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Deploying Gladiator V3 (Cool Names + Avatars)...");

    // 1. Read Source
    const sourcePath = path.resolve(__dirname, "../contracts/GladiatorV3_Flat.sol");
    const source = fs.readFileSync(sourcePath, 'utf8');

    const input = {
        language: 'Solidity',
        sources: { 'GladiatorV3_Flat.sol': { content: source } },
        settings: { outputSelection: { '*': { '*': ['*'] } } }
    };

    console.log("Compiling...");
    const output = JSON.parse(solc.compile(JSON.stringify(input)));
    
    if (output.errors) {
        output.errors.forEach(err => console.error(err.formattedMessage));
        if (output.errors.some(e => e.severity === 'error')) throw new Error("Compilation Failed");
    }

    const contract = output.contracts['GladiatorV3_Flat.sol']['GladiatorV3'];
    const abi = contract.abi;
    const bytecode = contract.evm.bytecode.object;

    // 2. Deploy
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const factory = new ethers.ContractFactory(abi, bytecode, wallet);
    console.log("Sending deploy tx...");
    const deployedContract = await factory.deploy(GLORY_ADDRESS);
    
    await deployedContract.waitForDeployment();
    
    const address = await deployedContract.getAddress();
    console.log("🎉 GLADIATOR V3 DEPLOYED TO:", address);
}

main().catch(console.error);