const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    const ADDR = "0xca4AfB8680581aD3717b0C466c444E8eBcB9923E"; // V6
    const GLORY = "0x1b33606416888c3c409617920982f0f6e6a77777";
    
    // Minimal ABI
    const NFT_ABI = [
        "function mint() external", 
        "function tokenURI(uint256) view returns (string)", 
        "function totalSupply() view returns (uint256)",
        "function mintPrice() view returns (uint256)"
    ];
    const TOKEN_ABI = ["function approve(address, uint256) returns (bool)"];

    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    const nft = new ethers.Contract(ADDR, NFT_ABI, wallet);
    const token = new ethers.Contract(GLORY, TOKEN_ABI, wallet);

    console.log("Checking V6 Supply...");
    let supply = await nft.totalSupply();
    console.log("Current Supply:", supply.toString());

    if(supply == 0n) {
        console.log("Minting first V6 token for test...");
        try {
            console.log("Approving...");
            await (await token.approve(ADDR, ethers.MaxUint256)).wait();
            console.log("Minting...");
            await (await nft.mint({ gasLimit: 500000 })).wait();
            console.log("Minted!");
        } catch(e) {
            console.error("Mint Failed:", e.message);
            return;
        }
    }

    const uri = await nft.tokenURI(0);
    console.log("URI Start:", uri.substring(0, 50));
    
    if (uri.startsWith("data:application/json;base64,")) {
        const base64 = uri.split(",")[1];
        const json = Buffer.from(base64, 'base64').toString();
        console.log("\n--- DECODED JSON ---");
        console.log(json);
    } else {
        console.log("URI is NOT Base64!");
    }
}

main();