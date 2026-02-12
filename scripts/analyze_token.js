const { ethers } = require("ethers");

async function main() {
    const GLORY_ADDRESS = "0x1b33606416888c3c409617920982f0f6e6a77777";
    const BURN_ADDRESS = "0x000000000000000000000000000000000000dEaD";
    
    // Guess common burn interfaces
    const ABI = [
        "function burn(uint256 amount) public",
        "function burnFrom(address account, uint256 amount) public",
        "function transfer(address to, uint256 amount) public returns (bool)"
    ];

    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const token = new ethers.Contract(GLORY_ADDRESS, ABI, provider);

    console.log("--- ANALYZING GLORY TOKEN ---");
    
    // Check if functions exist (by estimating gas or static calling)
    async function checkFunc(name, func) {
        try {
            // Use random address for 'from'
            const dummy = "0xe4768F14aEfEab20538FB1B8b7A6d76E649F0da7";
            await func.staticCall(1, { from: dummy }); // Try burning 1 wei
            console.log(`[?] ${name}: EXISTS (Revert reason might reveal logic)`);
        } catch(e) {
            const msg = e.reason || e.message;
            if (msg.includes("function selector")) {
                console.log(`[X] ${name}: NOT SUPPORTED (Function missing)`);
            } else {
                console.log(`[V] ${name}: EXISTS (Reverted with: ${msg})`);
            }
        }
    }

    await checkFunc("burn(amount)", token.burn);
    await checkFunc("burnFrom(account, amount)", token.burnFrom);
}

main();