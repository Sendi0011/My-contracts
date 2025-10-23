// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/SimpleToken.sol";
import "../src/NFTCollection.sol";
import "../src/Voting.sol";
import "../src/Marketplace.sol";
import "../src/Escrow.sol";
import "../src/Staking.sol";
import "../src/MultiSigWallet.sol";
import "../src/Lottery.sol";
import "../src/TimeLock.sol";
import "../src/Crowdfunding.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        console.log("Deploying contracts with account:", deployer);
        console.log("Account balance:", deployer.balance);

        // 1. Deploy SimpleToken with 1 million initial supply
        console.log("\n1. Deploying SimpleToken...");
        SimpleToken token = new SimpleToken(1000000);
        console.log("SimpleToken deployed at:", address(token));

        // 2. Deploy NFTCollection
        console.log("\n2. Deploying NFTCollection...");
        NFTCollection nft = new NFTCollection();
        console.log("NFTCollection deployed at:", address(nft));

        // 3. Deploy Voting
        console.log("\n3. Deploying Voting...");
        Voting voting = new Voting();
        console.log("Voting deployed at:", address(voting));

        // 4. Deploy Marketplace
        console.log("\n4. Deploying Marketplace...");
        Marketplace marketplace = new Marketplace();
        console.log("Marketplace deployed at:", address(marketplace));

        // 5. Deploy Escrow
        console.log("\n5. Deploying Escrow...");
        Escrow escrow = new Escrow();
        console.log("Escrow deployed at:", address(escrow));

        // 6. Deploy Staking
        console.log("\n6. Deploying Staking...");
        Staking staking = new Staking();
        console.log("Staking deployed at:", address(staking));

        // 7. Deploy MultiSigWallet with 2 of 3 confirmations required
        console.log("\n7. Deploying MultiSigWallet...");
        address[] memory owners = new address[](3);
        owners[0] = deployer;
        owners[1] = address(0x1234567890123456789012345678901234567890);
        owners[2] = address(0x2345678901234567890123456789012345678901);
        MultiSigWallet multiSig = new MultiSigWallet(owners, 2);
        console.log("MultiSigWallet deployed at:", address(multiSig));

        // 8. Deploy Lottery with 0.01 ETH ticket price
        console.log("\n8. Deploying Lottery...");
        Lottery lottery = new Lottery(0.01 ether);
        console.log("Lottery deployed at:", address(lottery));

        // 9. Deploy TimeLock
        console.log("\n9. Deploying TimeLock...");
        TimeLock timeLock = new TimeLock();
        console.log("TimeLock deployed at:", address(timeLock));

        // 10. Deploy Crowdfunding
        console.log("\n10. Deploying Crowdfunding...");
        Crowdfunding crowdfunding = new Crowdfunding();
        console.log("Crowdfunding deployed at:", address(crowdfunding));

        vm.stopBroadcast();

        // Save deployment addresses to file
        console.log("\n=== Deployment Summary ===");
        console.log("SimpleToken:", address(token));
        console.log("NFTCollection:", address(nft));
        console.log("Voting:", address(voting));
        console.log("Marketplace:", address(marketplace));
        console.log("Escrow:", address(escrow));
        console.log("Staking:", address(staking));
        console.log("MultiSigWallet:", address(multiSig));
        console.log("Lottery:", address(lottery));
        console.log("TimeLock:", address(timeLock));
        console.log("Crowdfunding:", address(crowdfunding));
    }
}
