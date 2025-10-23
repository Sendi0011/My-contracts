// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Crowdfunding {
    struct Campaign {
        address creator;
        uint256 goal;
        uint256 pledged;
        uint256 deadline;
        bool claimed;
    }

    uint256 public campaignCount;
    mapping(uint256 => Campaign) public campaigns;
    mapping(uint256 => mapping(address => uint256)) public pledges;

    event CampaignCreated(uint256 indexed campaignId, address indexed creator, uint256 goal, uint256 deadline);
    event Pledged(uint256 indexed campaignId, address indexed pledger, uint256 amount);
    event Unpledged(uint256 indexed campaignId, address indexed pledger, uint256 amount);
    event Claimed(uint256 indexed campaignId, uint256 amount);
    event Refunded(uint256 indexed campaignId, address indexed pledger, uint256 amount);

    function createCampaign(uint256 _goal, uint256 _durationInDays) public returns (uint256) {
        require(_goal > 0, "Goal must be greater than 0");
        require(_durationInDays > 0, "Duration must be positive");

        uint256 deadline = block.timestamp + (_durationInDays * 1 days);
        uint256 campaignId = campaignCount;

        campaigns[campaignId] =
            Campaign({creator: msg.sender, goal: _goal, pledged: 0, deadline: deadline, claimed: false});

        campaignCount++;
        emit CampaignCreated(campaignId, msg.sender, _goal, deadline);
        return campaignId;
    }

    function pledge(uint256 _campaignId) public payable {
        Campaign storage campaign = campaigns[_campaignId];
        require(block.timestamp < campaign.deadline, "Campaign ended");
        require(msg.value > 0, "Must pledge something");

        campaign.pledged += msg.value;
        pledges[_campaignId][msg.sender] += msg.value;

        emit Pledged(_campaignId, msg.sender, msg.value);
    }

    function unpledge(uint256 _campaignId, uint256 _amount) public {
        Campaign storage campaign = campaigns[_campaignId];
        require(block.timestamp < campaign.deadline, "Campaign ended");
        require(pledges[_campaignId][msg.sender] >= _amount, "Insufficient pledge");

        campaign.pledged -= _amount;
        pledges[_campaignId][msg.sender] -= _amount;

        payable(msg.sender).transfer(_amount);
        emit Unpledged(_campaignId, msg.sender, _amount);
    }

    function claim(uint256 _campaignId) public {
        Campaign storage campaign = campaigns[_campaignId];
        require(msg.sender == campaign.creator, "Not creator");
        require(block.timestamp >= campaign.deadline, "Campaign not ended");
        require(campaign.pledged >= campaign.goal, "Goal not reached");
        require(!campaign.claimed, "Already claimed");

        campaign.claimed = true;
        payable(campaign.creator).transfer(campaign.pledged);

        emit Claimed(_campaignId, campaign.pledged);
    }

    function refund(uint256 _campaignId) public {
        Campaign storage campaign = campaigns[_campaignId];
        require(block.timestamp >= campaign.deadline, "Campaign not ended");
        require(campaign.pledged < campaign.goal, "Goal was reached");

        uint256 pledgedAmount = pledges[_campaignId][msg.sender];
        require(pledgedAmount > 0, "No pledge to refund");

        pledges[_campaignId][msg.sender] = 0;
        payable(msg.sender).transfer(pledgedAmount);

        emit Refunded(_campaignId, msg.sender, pledgedAmount);
    }
}
