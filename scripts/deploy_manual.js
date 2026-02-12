const fs = require('fs');
const solc = require('solc');
const path = require('path');
const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("🔥 Starting Manual Compilation & Deploy...");

    // 1. Read Source
    const sourcePath = path.resolve(__dirname, "../contracts/GladiatorV2_Flat.sol");
    const source = fs.readFileSync(sourcePath, 'utf8');

    // 2. Prepare Compiler Input (No imports needed for Flat file)
    const input = {
        language: 'Solidity',
        sources: {
            'GladiatorV2_Flat.sol': {
                content: source
            }
        },
        settings: {
            outputSelection: {
                '*': {
                    '*': ['*']
                }
            }
        }
    };

    console.log("Compiling...");
    const output = JSON.parse(solc.compile(JSON.stringify(input)));

    if (output.errors) {
        let hasError = false;
        output.errors.forEach(err => {
            if (err.severity === 'error') hasError = true;
            console.error(err.formattedMessage);
        });
        if (hasError) throw new Error("Compilation Failed");
    }

    const contract = output.contracts['GladiatorV2_Flat.sol']['GladiatorV2'];
    const abi = contract.abi;
    const bytecode = contract.evm.bytecode.object;
    
    console.log("✅ Compilation Successful!");

    // 3. Deploy
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const factory = new ethers.ContractFactory(abi, bytecode, wallet);
    console.log("Sending deploy tx...");
    const deployedContract = await factory.deploy(GLORY_ADDRESS);
    
    console.log("Waiting for confirmation...");
    await deployedContract.waitForDeployment();
    
    const address = await deployedContract.getAddress();
    console.log("🎉 DEPLOYED TO:", address);
    
    // Save Artifact for frontend
    fs.writeFileSync("GladiatorV2_ABI.json", JSON.stringify(abi));
}

main().catch(console.error);