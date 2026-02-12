const { ethers } = require("ethers");
const fs = require("fs");
require("dotenv").config();

async function main() {
    console.log("🚀 Starting Direct Deployment...");

    // 1. Load Artifact
    const artifactPath = "artifacts/contracts/GladiatorV2.sol/GladiatorV2.json";
    if (!fs.existsSync(artifactPath)) {
        console.error("❌ Build artifact not found. Please run 'npx hardhat compile' first.");
        return;
    }
    const artifact = JSON.parse(fs.readFileSync(artifactPath, "utf8"));

    // 2. Setup Provider & Wallet
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const privateKey = process.env.PRIVATE_KEY;
    if (!privateKey) throw new Error("Missing PRIVATE_KEY in .env");
    
    const wallet = new ethers.Wallet(privateKey, provider);
    console.log("Deployer:", wallet.address);
    const bal = await provider.getBalance(wallet.address);
    console.log("Balance:", ethers.formatEther(bal), "BNB");

    // 3. Deploy
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";
    const factory = new ethers.ContractFactory(artifact.abi, artifact.bytecode, wallet);
    
    console.log("Sending deployment transaction...");
    const contract = await factory.deploy(GLORY_ADDRESS);
    
    console.log("⏳ Waiting for confirmation...");
    await contract.waitForDeployment();
    
    const address = await contract.getAddress();
    console.log("✅ GladiatorV2 Deployed to:", address);
}

main().catch(console.error);