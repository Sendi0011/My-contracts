// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Voting {
    struct Proposal {
        string description;
        uint256 voteCount;
        uint256 deadline;
        bool executed;
    }

    address public owner;
    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    uint256 public proposalCount;

    event ProposalCreated(uint256 indexed proposalId, string description, uint256 deadline);
    event Voted(uint256 indexed proposalId, address indexed voter);
    event ProposalExecuted(uint256 indexed proposalId);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not the owner");
        _;
    }

    function createProposal(string memory _description, uint256 _durationInDays) public onlyOwner {
        uint256 deadline = block.timestamp + (_durationInDays * 1 days);
        proposals[proposalCount] =
            Proposal({description: _description, voteCount: 0, deadline: deadline, executed: false});
        emit ProposalCreated(proposalCount, _description, deadline);
        proposalCount++;
    }

    function vote(uint256 _proposalId) public {
        require(_proposalId < proposalCount, "Invalid proposal");
        require(!hasVoted[_proposalId][msg.sender], "Already voted");
        require(block.timestamp < proposals[_proposalId].deadline, "Voting ended");

        hasVoted[_proposalId][msg.sender] = true;
        proposals[_proposalId].voteCount++;
        emit Voted(_proposalId, msg.sender);
    }

    function executeProposal(uint256 _proposalId) public onlyOwner {
        require(_proposalId < proposalCount, "Invalid proposal");
        require(block.timestamp >= proposals[_proposalId].deadline, "Voting not ended");
        require(!proposals[_proposalId].executed, "Already executed");

        proposals[_proposalId].executed = true;
        emit ProposalExecuted(_proposalId);
    }
}
