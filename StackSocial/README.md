# StackSocial - Bitcoin Social Network

A decentralized social network built on the Stacks blockchain where reputation is tied to Bitcoin and Stacks activity. Connect with fellow Bitcoiners and earn Social Score through meaningful engagement.

## 🚀 Features

- **Decentralized Profiles**: Create censorship-resistant member profiles with custom usernames and bios
- **Stacks (Posts)**: Share Bitcoin insights, news, and content with the community
- **Follow System**: Build your network by following other Bitcoin enthusiasts
- **Social Score**: Earn reputation through posts, followers, STX rewards, and Bitcoin activity
- **Stack Rewards**: Support great content creators by sending them STX directly
- **Bitcoin Integration**: Reputation tied to actual Bitcoin and Stacks ecosystem participation

## 🏗️ Architecture

StackSocial is built using:
- **Stacks Blockchain** - For smart contract execution and STX transactions
- **Clarity Smart Contracts** - Immutable, secure contract logic
- **Bitcoin Settlement** - All transactions ultimately settled on Bitcoin

### Smart Contract Features

- Member profile management with Social Score calculation
- Stack (post) creation and interaction (upvotes, rewards)
- Follow/follower relationship tracking  
- STX-based rewards system
- Reputation calculation based on:
  - Social activity (stacks, followers)
  - Rewards received from community
  - STX balance and staking
  - Time active in Bitcoin ecosystem

## 📋 Contract Functions

### Public Functions

- `join-social(username, bio)` - Join StackSocial with your profile
- `create-stack(content)` - Share content with the community
- `follow-member(member)` - Follow another social member
- `upvote-stack(stack-id)` - Upvote (like) a stack
- `reward-stack(stack-id, amount)` - Send STX rewards to stack author

### Read-Only Functions

- `get-member-profile(member)` - Get member profile data
- `get-stack(stack-id)` - Get stack details
- `is-following(follower, followed)` - Check follow relationship
- `get-member-stats(member)` - Get detailed member statistics
- `has-upvoted-stack(stack-id, member)` - Check if member upvoted a stack

## 📊 Social Score System

Your StackSocial Social Score is calculated from multiple factors:

- **Content Creation**: 10 points per stack (post)
- **Social Connections**: 5 points per follower
- **Community Rewards**: 1 point per STX received in rewards
- **STX Holdings**: Bonus points based on wallet balance
- **Platform Loyalty**: Time-based bonus for consistent participation

This creates a merit-based system where active, valuable community members gain higher Social Scores.

## 💡 Use Cases

- **Bitcoin Twitter Alternative**: Share Bitcoin insights and analysis
- **Content Creator Monetization**: Earn STX rewards directly from followers
- **Community Building**: Build reputation-based Bitcoin communities
- **Education Platform**: Share and learn about Bitcoin with gamified rewards
- **Developer Network**: Connect with other Bitcoin/Stacks developers

## 🛡️ Security Features

- **Immutable Stacks**: Content stored permanently on blockchain
- **Transparent Reputation**: All Social Score calculations are open and verifiable
- **Decentralized**: No central authority can censor or ban members
- **Bitcoin Security**: Inherits Bitcoin's security through Stacks

## 📊 Contract Statistics

- **Gas Efficient**: Optimized function calls with minimal STX fees
- **Scalable**: Designed to handle thousands of members and stacks
- **Upgradeable**: Modular design allows for future enhancements

## 🎯 Contract Variables & Maps

### Data Variables
- `next-stack-id` - Auto-incrementing ID for new stacks
- `network-fee` - Platform fee (currently 1 STX)

### Data Maps
- `social-members` - Member profiles and statistics
- `stacks` - All stack posts with metadata
- `social-follows` - Follow relationships between members
- `stack-upvotes` - Upvote records for stacks
- `stack-rewards` - Reward records for content creators
- `member-stats` - Detailed analytics for each member

## 🤝 Contributing

We welcome contributions from the Bitcoin community!

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request
