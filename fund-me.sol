// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24 ; 

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract FundMe {
    uint256 public minUSD = 5 * 1e18;

    address[] public funders;
    mapping(address => uint) public getAmountFunded ; 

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

    function withdraw () public {
        for(uint256 fundIndex = 0 ; fundIndex < funders.length ; fundIndex++){
            address funder = funders[fundIndex] ;
            getAmountFunded[funder] = 0 ; 
        }
    }

}
