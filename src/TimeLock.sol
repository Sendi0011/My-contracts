// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TimeLock {
    struct LockedFunds {
        uint256 amount;
        uint256 unlockTime;
        bool withdrawn;
    }

    mapping(address => LockedFunds[]) public userLocks;

    event FundsLocked(address indexed user, uint256 amount, uint256 unlockTime, uint256 lockId);
    event FundsWithdrawn(address indexed user, uint256 amount, uint256 lockId);

    function lockFunds(uint256 _unlockDuration) public payable {
        require(msg.value > 0, "Must send funds to lock");
        require(_unlockDuration > 0, "Duration must be positive");

        uint256 unlockTime = block.timestamp + _unlockDuration;

        userLocks[msg.sender].push(LockedFunds({amount: msg.value, unlockTime: unlockTime, withdrawn: false}));

        uint256 lockId = userLocks[msg.sender].length - 1;
        emit FundsLocked(msg.sender, msg.value, unlockTime, lockId);
    }

    function withdraw(uint256 _lockId) public {
        require(_lockId < userLocks[msg.sender].length, "Invalid lock ID");
        LockedFunds storage lock = userLocks[msg.sender][_lockId];

        require(!lock.withdrawn, "Already withdrawn");
        require(block.timestamp >= lock.unlockTime, "Funds still locked");

        lock.withdrawn = true;
        uint256 amount = lock.amount;

        payable(msg.sender).transfer(amount);
        emit FundsWithdrawn(msg.sender, amount, _lockId);
    }

    function getUserLockCount(address _user) public view returns (uint256) {
        return userLocks[_user].length;
    }

    function getUserLock(address _user, uint256 _lockId)
        public
        view
        returns (uint256 amount, uint256 unlockTime, bool withdrawn)
    {
        require(_lockId < userLocks[_user].length, "Invalid lock ID");
        LockedFunds memory lock = userLocks[_user][_lockId];
        return (lock.amount, lock.unlockTime, lock.withdrawn);
    }
}
