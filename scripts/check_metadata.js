const { ethers } = require("ethers");

async function main() {
    const ADDR = "0x73ca1F07a3C9d2B4D798D8D04c8a6158a9b768DC"; // V3
    const ABI = [
        "function totalSupply() view returns (uint256)",
        "function tokenURI(uint256) view returns (string)"
    ];
    
    const provider = new ethers.JsonRpcProvider("https://bsc-dataseed.binance.org/");
    const c = new ethers.Contract(ADDR, ABI, provider);
    
    const supply = await c.totalSupply();
    console.log("Total Supply:", supply.toString());
    
    if (supply > 0) {
        const uri = await c.tokenURI(0);
        console.log("URI Raw:", uri.substring(0, 50) + "...");
        
        if (uri.startsWith("data:application/json;base64,")) {
            const base64 = uri.split(",")[1];
            const json = Buffer.from(base64, 'base64').toString();
            console.log("\n--- JSON Metadata ---");
            console.log(json);
            
            try {
                const parsed = JSON.parse(json);
                console.log("\n--- Analysis ---");
                console.log("Image URL:", parsed.image);
                if (parsed.image.includes(".svg")) console.log("Format: SVG (Some markets may not render)");
            } catch(e) { console.error("Invalid JSON:", e.message); }
        }
    }
}

main();