// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract NFTCollection {
    string public name = "My NFT Collection";
    string public symbol = "MNFT";
    uint256 public tokenCounter;

    mapping(uint256 => address) public ownerOf;
    mapping(address => uint256) public balanceOf;
    mapping(uint256 => address) public getApproved;
    mapping(address => mapping(address => bool)) public isApprovedForAll;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    function mint(address _to) public returns (uint256) {
        uint256 tokenId = tokenCounter;
        ownerOf[tokenId] = _to;
        balanceOf[_to]++;
        tokenCounter++;
        emit Transfer(address(0), _to, tokenId);
        return tokenId;
    }

    function transferFrom(address _from, address _to, uint256 _tokenId) public {
        require(ownerOf[_tokenId] == _from, "Not the owner");
        require(
            msg.sender == _from || getApproved[_tokenId] == msg.sender || isApprovedForAll[_from][msg.sender],
            "Not authorized"
        );

        balanceOf[_from]--;
        balanceOf[_to]++;
        ownerOf[_tokenId] = _to;
        delete getApproved[_tokenId];

        emit Transfer(_from, _to, _tokenId);
    }

    function approve(address _approved, uint256 _tokenId) public {
        address owner = ownerOf[_tokenId];
        require(msg.sender == owner || isApprovedForAll[owner][msg.sender], "Not authorized");
        getApproved[_tokenId] = _approved;
        emit Approval(owner, _approved, _tokenId);
    }

    function setApprovalForAll(address _operator, bool _approved) public {
        isApprovedForAll[msg.sender][_operator] = _approved;
        emit ApprovalForAll(msg.sender, _operator, _approved);
    }
}
