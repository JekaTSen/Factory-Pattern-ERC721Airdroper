// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import "tools/10_homework/NFTAirdroper.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract DeployerAirdroperNFT is Ownable{

    uint256 private fee;
    mapping (address => address[]) private deployedContracts;

    constructor(uint256 _fee) Ownable(msg.sender) {
        fee = _fee;
    }

    event AirdropDeployedSuccessful(address deployer, address erc20Airdroper, uint256 fees, address _tokenAddress, uint256 _airdropAmount, uint256 timestamp);

    error InsuficcientFunds();
    error TransferError();
    error AddressShouldntBeZero();

    function deployNFTAirdroper(address _addressNFT, uint256 _amountOfNFT) external payable returns (address) {
        require(msg.value >= fee, InsuficcientFunds());
        require(_addressNFT != address(0), AddressShouldntBeZero());

        NFTAirdroper airdroper = new NFTAirdroper(_addressNFT, _amountOfNFT);
        _safeTransfer(owner(), msg.value);

        emit AirdropDeployedSuccessful(msg.sender, address(airdroper), msg.value, _addressNFT, _amountOfNFT, block.timestamp);
        return address(airdroper);
    }


    function _safeTransfer (address _to, uint256 _amount) internal {
        (bool success, ) = payable(_to).call{value : _amount}("");
        require(success, TransferError());
    } 

    
    function getDeployedContractsByUser (address _deployer) external view returns (address[] memory) {
        return deployedContracts[_deployer];
    }

}