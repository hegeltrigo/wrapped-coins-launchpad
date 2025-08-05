const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ERC20Wrapped", function() {
  let owner, user1, user2;
  let Token, token;
  let WrappedToken, wrappedToken;
  let Factory, factory;
  
  before(async function() {
    [owner, user1, user2] = await ethers.getSigners();
    
    Token = await ethers.getContractFactory("ERC20Mock");
    token = await Token.deploy("Test Token", "TEST", owner.address, ethers.parseEther("1000000"));
    await token.waitForDeployment();
    
    Factory = await ethers.getContractFactory("WrapperFactory");
    factory = await Factory.deploy(owner.address, 100, owner.address);
    await factory.waitForDeployment();
    
    const tx = await factory.connect(owner).createWrapper(token.target, "Wrapped Test", "wTEST");
    await tx.wait();
    
    const wrapperAddress = await factory.tokenToWrapper(token.target);
    wrappedToken = await ethers.getContractAt("ERC20Wrapped", wrapperAddress);
  });

  beforeEach(async function() {
    // Resetear balances antes de cada test
    if (await token.balanceOf(user1.address) > 0) {
      await token.connect(user1).transfer(owner.address, await token.balanceOf(user1.address));
    }
    if (await wrappedToken.balanceOf(user1.address) > 0) {
      await wrappedToken.connect(user1).transfer(owner.address, await wrappedToken.balanceOf(user1.address));
    }
  });

  it("should have correct initial balances", async function() {
    expect(await token.balanceOf(owner.address)).to.equal(ethers.parseEther("1000000"));
  });

  it("should deposit tokens correctly with fee", async function() {
    const depositAmount = ethers.parseEther("1000");
    await token.connect(owner).transfer(user1.address, depositAmount);
    
    await token.connect(user1).approve(wrappedToken.target, depositAmount);
    await wrappedToken.connect(user1).deposit(depositAmount);
    
    const expectedReceived = depositAmount * 99n / 100n;
    expect(await wrappedToken.balanceOf(user1.address)).to.equal(expectedReceived);
  });

  it("should withdraw tokens correctly", async function() {
    const depositAmount = ethers.parseEther("1000");
    const expectedWrapped = depositAmount * 99n / 100n;
    
    // Preparar estado
    await token.connect(owner).transfer(user1.address, depositAmount);
    await token.connect(user1).approve(wrappedToken.target, depositAmount);
    await wrappedToken.connect(user1).deposit(depositAmount);
    
    // Verificar estado pre-withdraw
    expect(await wrappedToken.balanceOf(user1.address)).to.equal(expectedWrapped);
    expect(await token.balanceOf(user1.address)).to.equal(0);
    
    // Ejecutar withdraw
    await wrappedToken.connect(user1).withdraw(expectedWrapped);
    
    // Verificar estado post-withdraw
    expect(await wrappedToken.balanceOf(user1.address)).to.equal(0);
    expect(await token.balanceOf(user1.address)).to.equal(expectedWrapped);
  });
});