const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    const ADDR = "0xC1CF001861148Df8006d8D2554D36e916E419F43"; // V4
    const ABI = ["function mint() external", "function tokenURI(uint256) view returns (string)", "function totalSupply() view returns (uint256)"];
    
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    const c = new ethers.Contract(ADDR, ABI, wallet);
    
    // 1. Approve (Skip for owner test if GLORY is needed, but assuming I have enough balance/allowance or I am owner)
    // Wait, mint costs 1000 GLORY. I need to approve first.
    // Or... I can just read URI if supply > 0.
    // Let's assume user will mint.
    
    // Check if anyone minted?
    const supply = await c.totalSupply();
    console.log("V4 Supply:", supply.toString());
    
    if(supply == 0n) {
        console.log("No supply yet. Waiting for user to mint.");
    } else {
        const uri = await c.tokenURI(0);
        console.log("URI Raw:", uri.substring(0, 50));
        if (uri.startsWith("data:application/json;base64,")) {
            const base64 = uri.split(",")[1];
            const json = Buffer.from(base64, 'base64').toString();
            console.log("JSON:", json);
        }
    }
}

main();