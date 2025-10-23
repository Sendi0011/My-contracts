// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Escrow {
    enum State {
        AWAITING_PAYMENT,
        AWAITING_DELIVERY,
        COMPLETE,
        REFUNDED
    }

    struct Transaction {
        address buyer;
        address seller;
        uint256 amount;
        State state;
    }

    uint256 public transactionCounter;
    mapping(uint256 => Transaction) public transactions;

    event TransactionCreated(
        uint256 indexed transactionId, address indexed buyer, address indexed seller, uint256 amount
    );
    event PaymentDeposited(uint256 indexed transactionId);
    event DeliveryConfirmed(uint256 indexed transactionId);
    event Refunded(uint256 indexed transactionId);

    function createTransaction(address _seller) public payable returns (uint256) {
        require(msg.value > 0, "Must send payment");
        require(_seller != address(0), "Invalid seller");
        require(_seller != msg.sender, "Buyer and seller cannot be the same");

        uint256 transactionId = transactionCounter;
        transactions[transactionId] =
            Transaction({buyer: msg.sender, seller: _seller, amount: msg.value, state: State.AWAITING_DELIVERY});
        transactionCounter++;

        emit TransactionCreated(transactionId, msg.sender, _seller, msg.value);
        emit PaymentDeposited(transactionId);
        return transactionId;
    }

    function confirmDelivery(uint256 _transactionId) public {
        Transaction storage txn = transactions[_transactionId];
        require(msg.sender == txn.buyer, "Only buyer can confirm");
        require(txn.state == State.AWAITING_DELIVERY, "Invalid state");

        txn.state = State.COMPLETE;
        payable(txn.seller).transfer(txn.amount);

        emit DeliveryConfirmed(_transactionId);
    }

    function refund(uint256 _transactionId) public {
        Transaction storage txn = transactions[_transactionId];
        require(msg.sender == txn.seller, "Only seller can refund");
        require(txn.state == State.AWAITING_DELIVERY, "Invalid state");

        txn.state = State.REFUNDED;
        payable(txn.buyer).transfer(txn.amount);

        emit Refunded(_transactionId);
    }
}
