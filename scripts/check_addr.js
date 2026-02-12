const { ethers } = require("ethers");

async function main() {
    // Address from Summary
    const GLADIATOR_SUMMARY = "0xC0015e9B51b652721C8a19bD67EBb29298E323dF";
    // Address I was using
    const GLADIATOR_CURRENT = "0x514A5D2743dCD99E920Cab2Aa8B9460637f9dD95";
    
    const GLORY = "0x1b33606416888c3c409617920982f0f6e6a77777";

    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    
    const ABI = [
        "function mintPrice() view returns (uint256)",
        "function gloryToken() view returns (address)",
        "function totalSupply() view returns (uint256)"
    ];

    async function check(name, addr) {
        console.log(`\nChecking ${name} (${addr})...`);
        const c = new ethers.Contract(addr, ABI, provider);
        try {
            const token = await c.gloryToken();
            console.log("  ✅ It is a Gladiator Contract!");
            console.log("  GLORY Token:", token);
            console.log("  Match User GLORY?", token.toLowerCase() === GLORY.toLowerCase());
            
            const price = await c.mintPrice();
            console.log("  Mint Price:", ethers.formatEther(price));
        } catch (e) {
            console.log("  ❌ Not a valid Gladiator contract (or read failed).");
            console.log("  Error:", e.shortMessage || e.message);
        }
    }

    await check("SUMMARY_ADDR", GLADIATOR_SUMMARY);
    await check("CURRENT_ADDR", GLADIATOR_CURRENT);
}

main();