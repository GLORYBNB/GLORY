const hre = require("hardhat");

async function main() {
    const CONTRACT_ADDRESS = "0x514A5D2743dCD99E920Cab2Aa8B9460637f9dD95";
    const Gladiator = await hre.ethers.getContractFactory("Gladiator");
    const contract = Gladiator.attach(CONTRACT_ADDRESS);

    console.log("Reading Gladiator Contract State...");
    
    try {
        const price = await contract.mintPrice();
        console.log("Mint Price:", hre.ethers.utils.formatEther(price), "GLORY");
        
        const token = await contract.gloryToken();
        console.log("GLORY Token Address:", token);
        
        const totalSupply = await contract.totalSupply();
        console.log("Total Supply:", totalSupply.toString());
        
        // Check if I can mint (as owner/deployer) to see if logic works
        // Note: Without GLORY, this will fail if logic requires it.
        // But read-only checks are safe.
    } catch (e) {
        console.error("Error reading contract:", e);
    }
}

main().catch(console.error);