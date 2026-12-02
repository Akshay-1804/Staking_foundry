// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract Staking is ReentrancyGuard {
    using SafeERC20 for IERC20;
    IERC20 public stakingTokenAddress;
    IERC20 public rewardTokenAddress;
    uint256 public rewardRate;
    mapping(address => uint256) public stakedBalance;
    mapping(address => uint256) public pendingRewards;
    mapping(address => uint256)public rewardCalculation;

    event Staked(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);
    event RewardClaimed(address indexed user, uint256 amount);

    constructor(address _stakingTokenAddress, address _rewardTokenAddress, uint256 _rewardRate ){
        require(_stakingTokenAddress != address(0),"invalid address");
        require(_rewardTokenAddress != address(0),"invalid address");
        stakingTokenAddress = IERC20(_stakingTokenAddress);
        rewardTokenAddress = IERC20(_rewardTokenAddress);
        rewardRate = _rewardRate;
    }

    function stake(uint256 _amount) external nonReentrant  {
        require(_amount > 0, "Invalid stake amount");
        _updateReward(msg.sender);
        stakingTokenAddress.safeTransferFrom(msg.sender,address(this),_amount);
        stakedBalance[msg.sender] += _amount;
        emit Staked(msg.sender, _amount);
    }

    function _updateReward(address account) internal  {
        uint256 elapsedTime = block.timestamp - rewardCalculation[account];
        uint256 stakedAmount = stakedBalance[account];
        uint256 calculate = (stakedAmount * rewardRate * elapsedTime) / (100 * 31536000);
        rewardCalculation[account] = block.timestamp;
        pendingRewards[account] += calculate;
    }

    function claimReward() external nonReentrant  {
        _updateReward(msg.sender);
        require(pendingRewards[msg.sender] != 0, "No rewards for withdraw");
        uint256 value = pendingRewards[msg.sender];
        pendingRewards[msg.sender] = 0;
        rewardTokenAddress.safeTransfer(msg.sender, value);
        emit RewardClaimed(msg.sender, value);
    }

    function withdraw( uint256 _amount) public nonReentrant  {
        require(_amount>0,"invalid amount");
        require(_amount <= stakedBalance[msg.sender],"withdrawal amount is greater than staked amount");
        _updateReward(msg.sender);
        stakedBalance[msg.sender] -= _amount;
        stakingTokenAddress.safeTransfer(msg.sender, _amount);
        emit Withdrawn(msg.sender,_amount);
    }
}