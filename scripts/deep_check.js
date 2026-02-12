const { ethers } = require("ethers");

async function main() {
    const ADDR = "0x514A5D2743dCD99E920Cab2Aa8B9460637f9dD95";
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    
    // Guess common view functions
    const ABI = [
        "function owner() view returns (address)",
        "function paused() view returns (bool)",
        "function whitelist(address) view returns (bool)",
        "function publicMintOpen() view returns (bool)"
    ];
    
    const c = new ethers.Contract(ADDR, ABI, provider);
    
    console.log("--- DEEP STATE CHECK ---");
    try {
        console.log("Owner:", await c.owner());
    } catch(e) { console.log("Owner: [Failed/Not Implemented]"); }

    try {
        console.log("Paused:", await c.paused());
    } catch(e) { console.log("Paused: [Failed/Not Implemented]"); }

    try {
        console.log("Public Mint Open:", await c.publicMintOpen());
    } catch(e) { console.log("Public Mint Open: [Failed/Not Implemented]"); }
}

main();