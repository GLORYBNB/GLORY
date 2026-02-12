const { ethers } = require("ethers");

async function main() {
    const CONTRACT_ADDRESS = "0x514A5D2743dCD99E920Cab2Aa8B9460637f9dD95";
    const ABI = [
        "function mintPrice() view returns (uint256)",
        "function gloryToken() view returns (address)",
        "function totalSupply() view returns (uint256)"
    ];

    // Ethers v6 syntax: new ethers.JsonRpcProvider
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, provider);

    console.log("Reading Contract State (Direct Ethers v6)...");
    
    try {
        const price = await contract.mintPrice();
        console.log("Mint Price:", ethers.formatEther(price), "GLORY");
        
        const token = await contract.gloryToken();
        console.log("GLORY Token Address:", token);
        
        const supply = await contract.totalSupply();
        console.log("Total Supply:", supply.toString());
        
    } catch (e) {
        console.error("Error:", e);
    }
}

main();