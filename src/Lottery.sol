// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Lottery {
    address public manager;
    address[] public players;
    uint256 public ticketPrice;

    event PlayerEntered(address indexed player);
    event WinnerPicked(address indexed winner, uint256 amount);

    constructor(uint256 _ticketPrice) {
        manager = msg.sender;
        ticketPrice = _ticketPrice;
    }

    modifier onlyManager() {
        require(msg.sender == manager, "Only manager can call");
        _;
    }

    function enter() public payable {
        require(msg.value >= ticketPrice, "Insufficient ticket price");
        players.push(msg.sender);

        if (msg.value > ticketPrice) {
            payable(msg.sender).transfer(msg.value - ticketPrice);
        }

        emit PlayerEntered(msg.sender);
    }

    function random() private view returns (uint256) {
        return uint256(keccak256(abi.encodePacked(block.difficulty, block.timestamp, players)));
    }

    function pickWinner() public onlyManager {
        require(players.length > 0, "No players");

        uint256 index = random() % players.length;
        address winner = players[index];
        uint256 prize = address(this).balance;

        payable(winner).transfer(prize);

        emit WinnerPicked(winner, prize);

        // Reset lottery
        players = new address[](0);
    }

    function getPlayers() public view returns (address[] memory) {
        return players;
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
