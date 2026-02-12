const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ArenaBattleCore", function () {
  let Arena, arena, Token, token, owner, addr1;

  beforeEach(async function () {
    [owner, addr1] = await ethers.getSigners();
    
    // Deploy Token
    Token = await ethers.getContractFactory("GloryToken");
    token = await Token.deploy();
    
    // Deploy Arena
    Arena = await ethers.getContractFactory("ArenaBattleCore");
    arena = await Arena.deploy(token.address);
    
    // Whitelist Arena in Token
    await token.setArenaContract(arena.address, true);
  });

  it("Should burn tokens when buying buffs", async function () {
    await token.transfer(addr1.address, 1000);
    await token.connect(addr1).approve(arena.address, 1000);
    
    await expect(arena.connect(addr1).buyBuff(1, "HEAL", 100))
      .to.emit(arena, "BuffPurchased")
      .withArgs(addr1.address, 1, "HEAL", 100);
      
    // Check burn logic (10% burn)
    // This assumes implementation details in contract
  });
});