// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Marketplace {
    struct Listing {
        address seller;
        uint256 price;
        bool active;
    }

    uint256 public listingCounter;
    mapping(uint256 => Listing) public listings;

    event ItemListed(uint256 indexed listingId, address indexed seller, uint256 price);
    event ItemSold(uint256 indexed listingId, address indexed buyer, address indexed seller, uint256 price);
    event ListingCancelled(uint256 indexed listingId);

    function createListing(uint256 _price) public returns (uint256) {
        require(_price > 0, "Price must be greater than 0");

        uint256 listingId = listingCounter;
        listings[listingId] = Listing({seller: msg.sender, price: _price, active: true});
        listingCounter++;

        emit ItemListed(listingId, msg.sender, _price);
        return listingId;
    }

    function buyItem(uint256 _listingId) public payable {
        Listing storage listing = listings[_listingId];
        require(listing.active, "Listing not active");
        require(msg.value >= listing.price, "Insufficient payment");

        listing.active = false;
        address seller = listing.seller;
        uint256 price = listing.price;

        payable(seller).transfer(price);

        if (msg.value > price) {
            payable(msg.sender).transfer(msg.value - price);
        }

        emit ItemSold(_listingId, msg.sender, seller, price);
    }

    function cancelListing(uint256 _listingId) public {
        Listing storage listing = listings[_listingId];
        require(listing.seller == msg.sender, "Not the seller");
        require(listing.active, "Listing not active");

        listing.active = false;
        emit ListingCancelled(_listingId);
    }
}
