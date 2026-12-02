//SPDX-License-Identifier : MIT
pragma solidity 0.8.24;
import {Test} from "forge-std/Test.sol";
import {ERC20} from "../lib/openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {IERC20Errors} from "../lib/openzeppelin-contracts/contracts/interfaces/draft-IERC6093.sol";
import {Staking} from "../src/Staking.sol";

contract MockERC20 is ERC20 {
    constructor(string memory _name, string memory _symbol)
        ERC20(_name, _symbol)
    {}

    function mint(address to, uint256 amount) external{
        _mint(to,amount);
    }
}

contract StakingTest is Test {
    MockERC20 public stakingToken; 
    MockERC20 public rewardToken;
    Staking public staking;
    uint256 public rewardRate = 10;

    function setUp() public {
        stakingToken = new MockERC20("GoldToken", "GT"); //contract address of staking token
        rewardToken = new MockERC20("RewardToken", "RT"); //contract address of reward token
        staking = new Staking(address (stakingToken),address (rewardToken),rewardRate); //contract address of staking contract 
    }

    function testDeployment() public view {
        assertEq(address(staking.stakingTokenAddress()),address(stakingToken), "staking token contract address mismatch" );
        assertEq(address(staking.rewardTokenAddress()),address(rewardToken), "reward token contract address mismatch" );
        assertEq(staking.rewardRate(), rewardRate, "Reward rate mismatch");
    }

    function testStake() public{
        address alice = makeAddr("alice");
        stakingToken.mint(alice, 100*10**18);
        vm.prank(alice); //Executing next call as alice 
        stakingToken.approve(address(staking),100*10**18);
        vm.prank(alice);
        staking.stake(100*10**18);
        assertEq(staking.stakedBalance(alice), 100*10**18, "Staking balance mmismatched");
        assertEq(stakingToken.balanceOf(address(staking)), 100*10**18, "Contract balance mismatched");
    }

    function testZeroAmountStake() public{
        address alice = makeAddr("alice");
        vm.expectRevert("Invalid stake amount");
        vm.prank(alice);
        staking.stake(0);
    }

    function testStakeWithoutApproval() public {
        address alice = makeAddr("alice");
        stakingToken.mint(alice, 100*10**18);
        vm.expectRevert(abi.encodeWithSelector(IERC20Errors.ERC20InsufficientAllowance.selector,address(staking), 0, 100000000000000000000));
        vm.prank(alice);
        staking.stake(100*10**18);
    }

    function testStakeMoreThanApproval() public{
        address alice = makeAddr("alice");
        stakingToken.mint(alice, 100*10**18);
        vm.prank(alice); //Executing next call as alice 
        stakingToken.approve(address(staking),100*10**18);
        vm.prank(alice);
        staking.stake(200*10**18);

    }
}

