const hre = require("hardhat");

async function main() {
    console.log("Deploying GladiatorV2 to BSC Mainnet...");

    // 1. Get GLORY Token Address
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";
    
    // 2. Deploy Contract
    const Contract = await hre.ethers.getContractFactory("GladiatorV2");
    // Pass GLORY address to constructor
    const contract = await Contract.deploy(GLORY_ADDRESS);

    await contract.waitForDeployment();

    const address = await contract.getAddress();
    console.log("✅ GladiatorV2 Deployed to:", address);
    
    console.log("Note: Please update FRONTEND with this new address!");
    console.log("Note: Please update SERVER with this new address!");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});