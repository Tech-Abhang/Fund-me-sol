// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24 ; 

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract FundMe {
    uint256 public minUSD = 5 * 1e18;

    address[] public funders;
    mapping(address => uint) public getAmountFunded ; 

    address public owner ;
    //constructor is a function which is called everytime in deployment
    constructor() { 
        owner = msg.sender ;
    }

    function fund () public payable {
        // Allow users to send eth - payable keyword
        //atleast one eth setting minimum eth to send
        require(getConversionRate(msg.value) > 1e18 , "send atleast one eth "); // 1e18 = 1ETH; 
        funders.push(msg.sender);
        getAmountFunded[msg.sender] += msg.value; 
    }

    function getPrice() public view returns(uint256) {
        //Address 0x694AA1769357215DE4FAC081bf1f309aDC325306
        //ABI 
        AggregatorV3Interface priceFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306) ; 
        (/* uint80 roundId */, int256 price, /*uint256 startedAt*/, /*uint256 updatedAt*/, /*uint80 answeredInRound*/) = priceFeed.latestRoundData();
        return uint256(price) * 1e10 ;
    }

    function getConversionRate(uint256 ethAmount) public view returns(uint256) {
        uint256 ethPrice = getPrice() ; 
        uint256 ethAmountInUsd = (ethPrice * ethAmount) / 1e18;
        return ethAmountInUsd;
    }

    function withdraw () public onlyOwner {
        for(uint256 fundIndex = 0 ; fundIndex < funders.length ; fundIndex++){
            address funder = funders[fundIndex] ;
            getAmountFunded[funder] = 0 ; 
        }
        funders = new address[](0) ; 

        // // tranfer (if fails error and revert the transaction)
        // // msg.sender = address
        // // payable(msg.sender) = payable address
        // payable(msg.sender).transfer(address(this).balance);

        // //send (if fails returns boolean but doesnot revert the transaction)
        // bool sendSuccess = payable(msg.sender).send(address(this).balance) ; 
        // //require will revert the transaction
        // require(sendSuccess, "send failed");

        //call (returns boolean like send and allows us to use )
        (bool callSuccess , ) = payable(msg.sender).call{value:address(this).balance}("");
        require(callSuccess,"send failed");

    }


    //modifier is morelike middleware
    modifier onlyOwner() {
        require(msg.sender == owner , "Sender not owner") ; 
        _; //similar to next in middleware , it shows whenever withdraw function is called require is called then the rest of the function.
    }
}
