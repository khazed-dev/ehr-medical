const DIDRegistry = artifacts.require("DIDRegistry");
const EHRStorage = artifacts.require("EHRStorage");
const AccessControl = artifacts.require("AccessControl");

module.exports = async function(deployer) {
  // Deploy DIDRegistry first
  await deployer.deploy(DIDRegistry);
  const didRegistry = await DIDRegistry.deployed();
  console.log("DIDRegistry deployed at:", didRegistry.address);
  
  // Deploy EHRStorage with DIDRegistry address
  await deployer.deploy(EHRStorage, didRegistry.address);
  const ehrStorage = await EHRStorage.deployed();
  console.log("EHRStorage deployed at:", ehrStorage.address);
  
  // Deploy AccessControl with both addresses
  await deployer.deploy(AccessControl, didRegistry.address, ehrStorage.address);
  const accessControl = await AccessControl.deployed();
  console.log("AccessControl deployed at:", accessControl.address);
  
  // Save contract addresses to a file
  const fs = require('fs');
  const contractAddresses = {
    DIDRegistry: didRegistry.address,
    EHRStorage: ehrStorage.address,
    AccessControl: accessControl.address,
    networkId: await web3.eth.net.getId(),
    deployedAt: new Date().toISOString()
  };
  
  fs.writeFileSync(
    './deployed-addresses.json',
    JSON.stringify(contractAddresses, null, 2)
  );
  
  console.log("\n=== Deployment Summary ===");
  console.log("DIDRegistry:", didRegistry.address);
  console.log("EHRStorage:", ehrStorage.address);
  console.log("AccessControl:", accessControl.address);
  console.log("==========================\n");
};
