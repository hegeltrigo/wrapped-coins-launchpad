const { ethers, upgrades } = require("hardhat");

async function main() {
  const [admin] = await ethers.getSigners();
  
  console.log("Deploying WrapperFactory with admin:", admin.address);
  
  const Factory = await ethers.getContractFactory("WrapperFactory");
  const factory = await Factory.deploy(
    admin.address, 
    100, // 1% fee
    admin.address // Initial fee receiver
  );
  
  await factory.waitForDeployment();
  
  console.log("WrapperFactory deployed to:", await factory.getAddress());
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });