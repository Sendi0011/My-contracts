// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSigWallet {
    address[] public owners;
    uint256 public requiredConfirmations;

    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 confirmations;
    }

    mapping(uint256 => Transaction) public transactions;
    mapping(uint256 => mapping(address => bool)) public isConfirmed;
    mapping(address => bool) public isOwner;
    uint256 public transactionCount;

    event Deposit(address indexed sender, uint256 amount);
    event SubmitTransaction(uint256 indexed txId, address indexed owner, address indexed to, uint256 value);
    event ConfirmTransaction(uint256 indexed txId, address indexed owner);
    event ExecuteTransaction(uint256 indexed txId, address indexed owner);

    modifier onlyOwner() {
        require(isOwner[msg.sender], "Not owner");
        _;
    }

    constructor(address[] memory _owners, uint256 _requiredConfirmations) {
        require(_owners.length > 0, "Owners required");
        require(_requiredConfirmations > 0 && _requiredConfirmations <= _owners.length, "Invalid confirmations");

        for (uint256 i = 0; i < _owners.length; i++) {
            address owner = _owners[i];
            require(owner != address(0), "Invalid owner");
            require(!isOwner[owner], "Duplicate owner");

            isOwner[owner] = true;
            owners.push(owner);
        }

        requiredConfirmations = _requiredConfirmations;
    }

    function submitTransaction(address _to, uint256 _value, bytes memory _data) public onlyOwner {
        uint256 txId = transactionCount;
        transactions[txId] = Transaction({to: _to, value: _value, data: _data, executed: false, confirmations: 0});
        transactionCount++;

        emit SubmitTransaction(txId, msg.sender, _to, _value);
    }

    function confirmTransaction(uint256 _txId) public onlyOwner {
        require(_txId < transactionCount, "Invalid transaction");
        require(!isConfirmed[_txId][msg.sender], "Already confirmed");
        require(!transactions[_txId].executed, "Already executed");

        isConfirmed[_txId][msg.sender] = true;
        transactions[_txId].confirmations++;

        emit ConfirmTransaction(_txId, msg.sender);
    }

    function executeTransaction(uint256 _txId) public onlyOwner {
        require(_txId < transactionCount, "Invalid transaction");
        Transaction storage txn = transactions[_txId];
        require(!txn.executed, "Already executed");
        require(txn.confirmations >= requiredConfirmations, "Not enough confirmations");

        txn.executed = true;

        (bool success,) = txn.to.call{value: txn.value}(txn.data);
        require(success, "Transaction failed");

        emit ExecuteTransaction(_txId, msg.sender);
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }
}
