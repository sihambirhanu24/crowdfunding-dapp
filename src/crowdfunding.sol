// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "openzeppelin/security/ReentrancyGuard.sol";
import "openzeppelin/utils/math/SafeCast.sol";

contract Crowdfunding is ReentrancyGuard {
    struct Campaign {
        uint256 id;
        address payable creator;
        string title;
        string description;
        uint256 goal;
        uint256 deadline;
        uint256 pledged;
        bool claimed;
        bool completed;
    }

    uint256 public campaignCount;
    mapping(uint256 => Campaign) public campaigns;
    mapping(uint256 => mapping(address => uint256)) public pledges;

    event CampaignCreated(uint256 indexed campaignId, address indexed creator, uint256 goal, uint256 deadline);
    event Pledged(uint256 indexed campaignId, address indexed backer, uint256 amount);
    event GoalReached(uint256 indexed campaignId, uint256 totalPledged);
    event FundsClaimed(uint256 indexed campaignId, address indexed creator, uint256 amount);
    event FundsRefunded(uint256 indexed campaignId, address indexed backer, uint256 amount);

    error Crowdfunding__GoalTooLow();
    error Crowdfunding__DeadlineTooShort();
    error Crowdfunding__CampaignNotFound();
    error Crowdfunding__CampaignEnded();
    error Crowdfunding__AlreadyClaimed();
    error Crowdfunding__NotBacker();
    error Crowdfunding__NoFundsToRefund();

    constructor() {
        campaignCount = 0;
    }

    /// @notice Create a new crowdfunding campaign
    /// @param _title Campaign title
    /// @param _description Campaign description
    /// @param _goal Funding goal in wei
    /// @param _durationDays Campaign duration in days
    function createCampaign(string memory _title, string memory _description, uint256 _goal, uint256 _durationDays)
        external
        returns (uint256)
    {
        if (_goal < 0.01 ether) revert Crowdfunding__GoalTooLow();
        if (_durationDays < 1 || _durationDays > 90) revert Crowdfunding__DeadlineTooShort();

        campaignCount++;
        uint256 campaignId = campaignCount;

        campaigns[campaignId] = Campaign({
            id: campaignId,
            creator: payable(msg.sender),
            title: _title,
            description: _description,
            goal: _goal,
            deadline: block.timestamp + (_durationDays * 1 days),
            pledged: 0,
            claimed: false,
            completed: false
        });

        emit CampaignCreated(campaignId, msg.sender, _goal, campaigns[campaignId].deadline);
        return campaignId;
    }

    /// @notice Pledge ETH to a campaign
    /// @param _campaignId The campaign ID to support
    function pledge(uint256 _campaignId) external payable nonReentrant {
        Campaign storage campaign = campaigns[_campaignId];

        if (campaign.id == 0) revert Crowdfunding__CampaignNotFound();
        if (block.timestamp > campaign.deadline) revert Crowdfunding__CampaignEnded();
        if (msg.value == 0) revert();

        campaign.pledged += msg.value;
        pledges[_campaignId][msg.sender] += msg.value;

        emit Pledged(_campaignId, msg.sender, msg.value);

        // Check if goal reached
        if (campaign.pledged >= campaign.goal && !campaign.completed) {
            campaign.completed = true;
            emit GoalReached(_campaignId, campaign.pledged);
        }
    }

    /// @notice Claim funds if goal was reached
    /// @param _campaignId The campaign ID
    function claimFunds(uint256 _campaignId) external nonReentrant {
        Campaign storage campaign = campaigns[_campaignId];

        if (campaign.id == 0) revert Crowdfunding__CampaignNotFound();
        if (msg.sender != campaign.creator) revert();
        if (block.timestamp <= campaign.deadline) revert Crowdfunding__CampaignEnded();
        if (!campaign.completed) revert();
        if (campaign.claimed) revert Crowdfunding__AlreadyClaimed();

        uint256 amount = campaign.pledged;
        campaign.claimed = true;

        (bool success,) = campaign.creator.call{value: amount}("");
        require(success, "Transfer failed");

        emit FundsClaimed(_campaignId, campaign.creator, amount);
    }

    /// @notice Refund pledge if goal not reached after deadline
    /// @param _campaignId The campaign ID
    function refund(uint256 _campaignId) external nonReentrant {
        Campaign storage campaign = campaigns[_campaignId];

        if (campaign.id == 0) revert Crowdfunding__CampaignNotFound();
        if (block.timestamp <= campaign.deadline) revert Crowdfunding__CampaignEnded();
        if (campaign.completed) revert();

        uint256 pledgeAmount = pledges[_campaignId][msg.sender];
        if (pledgeAmount == 0) revert Crowdfunding__NoFundsToRefund();

        pledges[_campaignId][msg.sender] = 0;

        (bool success,) = msg.sender.call{value: pledgeAmount}("");
        require(success, "Refund failed");

        emit FundsRefunded(_campaignId, msg.sender, pledgeAmount);
    }

    /// @notice Get campaign details
    function getCampaign(uint256 _campaignId)
        external
        view
        returns (
            address creator,
            string memory title,
            string memory description,
            uint256 goal,
            uint256 deadline,
            uint256 pledged,
            bool claimed,
            bool completed
        )
    {
        Campaign storage c = campaigns[_campaignId];
        return (c.creator, c.title, c.description, c.goal, c.deadline, c.pledged, c.claimed, c.completed);
    }

    /// @notice Check if campaign is active
    function isCampaignActive(uint256 _campaignId) external view returns (bool) {
        Campaign storage c = campaigns[_campaignId];
        return c.id != 0 && block.timestamp <= c.deadline;
    }
}
