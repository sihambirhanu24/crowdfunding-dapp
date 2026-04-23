pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/Crowdfunding.sol";

contract CrowdfundingTest is Test {
    Crowdfunding public crowdfunding;
    address public creator = makeAddr("creator");
    address public backer1 = makeAddr("backer1");
    address public backer2 = makeAddr("backer2");

    function setUp() public {
        crowdfunding = new Crowdfunding();

        
        vm.deal(backer1, 10 ether);
        vm.deal(backer2, 10 ether);
    }

    function test_CreateCampaign() public {
        vm.prank(creator);
        uint256 campaignId = crowdfunding.createCampaign("Test Campaign", "Testing crowdfunding", 1 ether, 30);

        assertEq(campaignId, 1);

        (address cCreator,,, uint256 goal, uint256 deadline, uint256 pledged, bool claimed, bool completed) =
            crowdfunding.getCampaign(1);

        assertEq(cCreator, creator);
        assertEq(goal, 1 ether);
        assertEq(pledged, 0);
        assertFalse(claimed);
        assertFalse(completed);
    }

    function test_PledgeToCampaign() public {
        vm.prank(creator);
        crowdfunding.createCampaign("Test", "Desc", 1 ether, 30);

        vm.prank(backer1);
        crowdfunding.pledge{value: 0.5 ether}(1);

        (,,,,, uint256 pledged,,) = crowdfunding.getCampaign(1);
        assertEq(pledged, 0.5 ether);
        assertEq(crowdfunding.pledges(1, backer1), 0.5 ether);
    }

    function test_GoalReached() public {
        vm.prank(creator);
        crowdfunding.createCampaign("Test", "Desc", 1 ether, 30);

        vm.prank(backer1);
        crowdfunding.pledge{value: 0.6 ether}(1);

        vm.prank(backer2);
        crowdfunding.pledge{value: 0.4 ether}(1);

       
        (,,,,,,, bool completed) = crowdfunding.getCampaign(1);
        assertTrue(completed);
    }

    function test_ClaimFunds() public {
        vm.prank(creator);
        crowdfunding.createCampaign("Test", "Desc", 1 ether, 1);

        vm.prank(backer1);
        crowdfunding.pledge{value: 1 ether}(1);

       
        vm.warp(block.timestamp + 2 days);

        uint256 initialBalance = creator.balance;
        vm.prank(creator);
        crowdfunding.claimFunds(1);

        assertEq(creator.balance, initialBalance + 1 ether);

        (,,,,,,, bool claimed) = crowdfunding.getCampaign(1);
        assertTrue(claimed);
    }

    function test_Refund_WhenGoalNotMet() public {
        vm.prank(creator);
        crowdfunding.createCampaign("Test", "Desc", 1 ether, 1);

        vm.prank(backer1);
        crowdfunding.pledge{value: 0.3 ether}(1);

        vm.warp(block.timestamp + 2 days);

        uint256 initialBalance = backer1.balance;
        vm.prank(backer1);
        crowdfunding.refund(1);

        assertGt(backer1.balance, initialBalance);
        assertEq(crowdfunding.pledges(1, backer1), 0);
    }

    function test_Revert_PledgeAfterDeadline() public {
        vm.prank(creator);
        crowdfunding.createCampaign("Test", "Desc", 1 ether, 1);

        vm.warp(block.timestamp + 2 days);

        vm.prank(backer1);
        vm.expectRevert(Crowdfunding.Crowdfunding__CampaignEnded.selector);
        crowdfunding.pledge{value: 0.1 ether}(1);
    }

    function test_Revert_ClaimBeforeDeadline() public {
        vm.prank(creator);
        crowdfunding.createCampaign("Test", "Desc", 1 ether, 30);

        vm.prank(creator);
        vm.expectRevert(Crowdfunding.Crowdfunding__CampaignEnded.selector);
        crowdfunding.claimFunds(1);
    }
}
