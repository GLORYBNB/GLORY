const { ethers } = require("ethers");

async function main() {
    const CONTRACT_ADDRESS = "0x514A5D2743dCD99E920Cab2Aa8B9460637f9dD95";
    // GLORY Token from user memory
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777"; 

    // Minimal ABI to check state
    const ABI = [
        "function mintPrice() view returns (uint256)",
        "function gloryToken() view returns (address)",
        "function mint() external payable" // Check if this is actually payable or not in logic
    ];

    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, provider);

    console.log("--- DEBUGGING CONTRACT ---");
    
    try {
        const token = await contract.gloryToken();
        console.log("1. GLORY Token Configured:", token);
        console.log("   Expected:", GLORY_ADDRESS);
        
        if (token.toLowerCase() !== GLORY_ADDRESS.toLowerCase()) {
            console.error("   MISMATCH! Contract is using a different token!");
        }

        const price = await contract.mintPrice();
        console.log("2. Mint Price:", ethers.formatEther(price));

        // Simulate a call to see if it reverts immediately
        // We simulate sending 0 ETH.
        try {
            await contract.mint.staticCall({ value: 0 });
            console.log("3. Mint Simulation (0 BNB): SUCCESS (Logic allows execution)");
        } catch (e) {
            console.log("3. Mint Simulation (0 BNB): FAILED");
            console.log("   Reason:", e.reason || e.message);
            console.log("   Interpretation: If it requires GLORY transfer, simulation fails because msg.sender (0x0) has no GLORY/Allowance.");
        }

    } catch (e) {
        console.error("Error:", e);
    }
}

main();