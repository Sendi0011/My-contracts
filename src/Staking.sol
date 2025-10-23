// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Staking {
    uint256 public constant REWARD_RATE = 10; // 10% annual reward rate
    uint256 public constant YEAR = 365 days;

    struct Stake {
        uint256 amount;
        uint256 timestamp;
        uint256 rewards;
    }

    mapping(address => Stake) public stakes;
    uint256 public totalStaked;

    event Staked(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount, uint256 rewards);
    event RewardsClaimed(address indexed user, uint256 rewards);

    function stake() public payable {
        require(msg.value > 0, "Cannot stake 0");

        if (stakes[msg.sender].amount > 0) {
            stakes[msg.sender].rewards += calculateRewards(msg.sender);
        }

        stakes[msg.sender].amount += msg.value;
        stakes[msg.sender].timestamp = block.timestamp;
        totalStaked += msg.value;

        emit Staked(msg.sender, msg.value);
    }

    function calculateRewards(address _user) public view returns (uint256) {
        Stake memory userStake = stakes[_user];
        if (userStake.amount == 0) return 0;

        uint256 duration = block.timestamp - userStake.timestamp;
        uint256 rewards = (userStake.amount * REWARD_RATE * duration) / (100 * YEAR);
        return rewards;
    }

    function claimRewards() public {
        uint256 rewards = calculateRewards(msg.sender) + stakes[msg.sender].rewards;
        require(rewards > 0, "No rewards to claim");

        stakes[msg.sender].rewards = 0;
        stakes[msg.sender].timestamp = block.timestamp;

        payable(msg.sender).transfer(rewards);
        emit RewardsClaimed(msg.sender, rewards);
    }

    function withdraw() public {
        Stake memory userStake = stakes[msg.sender];
        require(userStake.amount > 0, "No stake to withdraw");

        uint256 rewards = calculateRewards(msg.sender) + userStake.rewards;
        uint256 total = userStake.amount + rewards;

        totalStaked -= userStake.amount;
        delete stakes[msg.sender];

        payable(msg.sender).transfer(total);
        emit Withdrawn(msg.sender, userStake.amount, rewards);
    }

    receive() external payable {}
}
