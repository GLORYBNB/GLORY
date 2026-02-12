const { ethers } = require("ethers");

async function main() {
    const ADDR = "0x73ca1F07a3C9d2B4D798D8D04c8a6158a9b768DC"; // V3
    const ABI = [
        "function totalSupply() view returns (uint256)",
        "function getStats(uint256) view returns (tuple(string name, uint256 strength, uint256 agility, uint256 intelligence, uint256 level, uint256 exp))",
        "function tokenURI(uint256) view returns (string)"
    ];
    
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const c = new ethers.Contract(ADDR, ABI, provider);
    
    try {
        const supply = await c.totalSupply();
        console.log("Total Supply:", supply.toString());
        
        for(let i=0; i<supply; i++) {
            console.log(`--- Token #${i} ---`);
            const s = await c.getStats(i);
            console.log("Stats Raw:", s);
            console.log("Name:", s.name);
            console.log("Str:", s.strength.toString());
            
            const uri = await c.tokenURI(i);
            console.log("URI Start:", uri.substring(0, 50));
            if(uri.startsWith("data:")) {
                const json = Buffer.from(uri.split(",")[1], 'base64').toString();
                console.log("JSON:", json);
            }
        }
    } catch(e) {
        console.error("Error:", e);
    }
}

main();