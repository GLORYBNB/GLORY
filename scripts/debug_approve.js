const { ethers } = require("ethers");

async function main() {
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";
    const SPENDER = "0x514A5D2743dCD99E920Cab2Aa8B9460637f9dD95"; // Gladiator

    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const token = new ethers.Contract(GLORY_ADDRESS, [
        "function approve(address spender, uint256 amount) public returns (bool)",
        "function decimals() view returns (uint8)"
    ], provider);

    console.log("--- DEBUGGING APPROVE ---");
    
    // Simulate Approve from a random address (Address(0) usually fails, so we use a random one)
    // Actually, we can't simulate write operations easily without a funded wallet via staticCall if the logic checks balance (standard approve doesn't check balance, only spender).
    // But we can check if the function exists and doesn't revert on basic calls.
    
    try {
        const decimals = await token.decimals();
        console.log("Decimals:", decimals);
        
        // Simulate call
        // Note: staticCall for approve might return true if successful, or revert.
        // We use the new wallet address generated earlier just for simulation context
        const TEST_WALLET = "0xe4768F14aEfEab20538FB1B8b7A6d76E649F0da7"; 
        
        console.log("Simulating approve...");
        const result = await token.approve.staticCall(SPENDER, ethers.MaxUint256, { from: TEST_WALLET });
        console.log("Approve Simulation: SUCCESS", result);
        
    } catch (e) {
        console.log("Approve Simulation: FAILED");
        console.log("Reason:", e.reason || e.message);
        
        if (e.code === 'CALL_EXCEPTION') {
            console.log("Likely causes: Contract Paused? Blacklist? Non-standard ERC20?");
        }
    }
}

main();