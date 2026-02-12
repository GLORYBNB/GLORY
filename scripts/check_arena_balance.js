const { ethers } = require("ethers");
const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");

const GLORY = "0x1b33606416888c3c409617920982f0f6e6a77777";
const ARENA = "0xdBad132e2D255175b6266222B40073aDf983b2C9";

const ABI = ["function balanceOf(address) view returns (uint256)"];
const contract = new ethers.Contract(GLORY, ABI, provider);

async function main() {
    try {
        const bal = await contract.balanceOf(ARENA);
        console.log("ARENA V3 BALANCE:", ethers.formatEther(bal));
    } catch(e) {
        console.log("Error:", e.message);
    }
}
main();