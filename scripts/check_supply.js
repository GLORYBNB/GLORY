const { ethers } = require("ethers");

async function main() {
    const ADDR = "0x30e493B01135C4cbba504dEa04102710EE98314C";
    const ABI = [
        "function totalSupply() view returns (uint256)",
        "function ownerOf(uint256) view returns (address)",
        "function tokenURI(uint256) view returns (string)"
    ];
    
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const c = new ethers.Contract(ADDR, ABI, provider);
    
    const supply = await c.totalSupply();
    console.log("Total Supply:", supply.toString());
    
    if (supply > 0) {
        const owner = await c.ownerOf(0);
        console.log("Token #0 Owner:", owner);
        const uri = await c.tokenURI(0);
        console.log("Token #0 URI:", uri.substring(0, 50) + "...");
    }
}

main();