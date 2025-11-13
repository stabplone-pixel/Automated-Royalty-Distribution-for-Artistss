# 🎵 Automated Royalty Distribution for Artists

A Clarity smart contract that enables automated, transparent, and trustless royalty distribution for musicians and artists on the Stacks blockchain.

## 🎯 Overview

This smart contract provides a complete system for managing music tracks, artist registrations, revenue tracking, and automated royalty distributions. Artists can register, create tracks, add collaborators with custom percentage splits, and automatically distribute earnings in a transparent and decentralized manner.

## ✨ Features

- 🎤 **Artist Registration**: Register as an artist with a unique identity on the blockchain
- 🎶 **Track Management**: Create and manage music tracks with metadata
- 🤝 **Collaborator Support**: Add multiple collaborators to tracks with custom royalty percentages
- 💰 **Revenue Tracking**: Automatic revenue collection with platform fee deduction
- 🔄 **Automated Distribution**: Distribute royalties to artist balances automatically
- 💸 **Withdrawal System**: Artists can withdraw their earnings at any time
- 🛡️ **Platform Fees**: Configurable platform fee (0-20%, default 5%)
- 📊 **Transparent Records**: All earnings and transactions are recorded on-chain
- 🔒 **Access Control**: Track owners have full control over their content

## 📋 Contract Functions

### Read-Only Functions

- `(get-artist (artist-address principal))` - Retrieve artist information
- `(get-track (track-id uint))` - Retrieve track details
- `(get-royalty-split (split-id uint))` - Get royalty split information
- `(get-artist-balance (artist-address principal))` - Check artist's withdrawable balance
- `(get-collaborator-info (track-id uint) (collaborator principal))` - Get collaborator details for a track
- `(get-platform-fee-percentage)` - Get current platform fee percentage
- `(get-total-platform-fees)` - Get total platform fees collected
- `(get-next-track-id)` - Get the next available track ID

### Public Functions

#### Artist Management
- `(register-artist (name (string-ascii 50)))` - Register as a new artist
- `(deactivate-artist)` - Deactivate your artist account

#### Track Management
- `(create-track (title (string-ascii 100)))` - Create a new track (must be registered artist)
- `(deactivate-track (track-id uint))` - Deactivate a track
- `(add-collaborator (track-id uint) (collaborator principal) (percentage uint))` - Add a collaborator with royalty split

#### Revenue & Distribution
- `(add-revenue (track-id uint) (amount uint))` - Add revenue to a track (transfers STX to contract)
- `(distribute-royalties (track-id uint))` - Distribute royalties to the artist's balance
- `(distribute-with-collaborators (track-id uint))` - Distribute royalties including collaborators
- `(withdraw-earnings)` - Withdraw your accumulated earnings

#### Platform Management (Owner Only)
- `(set-platform-fee (new-fee uint))` - Set platform fee (0-20%)
- `(withdraw-platform-fees (recipient principal))` - Withdraw collected platform fees

## 🚀 Usage Guide

### 1. Register as an Artist

```clarity
(contract-call? .Automated-Royalty-Distribution-for-Artists register-artist "Artist Name")
```

### 2. Create a Track

```clarity
(contract-call? .Automated-Royalty-Distribution-for-Artists create-track "My Awesome Song")
```

### 3. Add Collaborators (Optional)

```clarity
(contract-call? .Automated-Royalty-Distribution-for-Artists add-collaborator u1 'ST1COLLABORATOR 30)
```

### 4. Add Revenue to Track

```clarity
(contract-call? .Automated-Royalty-Distribution-for-Artists add-revenue u1 u1000000)
```

### 5. Distribute Royalties

```clarity
(contract-call? .Automated-Royalty-Distribution-for-Artists distribute-royalties u1)
```

### 6. Withdraw Earnings

```clarity
(contract-call? .Automated-Royalty-Distribution-for-Artists withdraw-earnings)
```

## 📊 Data Structures

### Artists Map
```clarity
{
    name: (string-ascii 50),
    total-earned: uint,
    withdrawn: uint,
    registered-at: uint,
    active: bool
}
```

### Tracks Map
```clarity
{
    title: (string-ascii 100),
    artist: principal,
    total-revenue: uint,
    royalty-pool: uint,
    created-at: uint,
    active: bool
}
```

### Collaborators Map
```clarity
{
    percentage: uint,
    earnings: uint
}
```

## 🔐 Error Codes

- `u100` - Owner only operation
- `u101` - Not found (artist, track, or data)
- `u102` - Already exists
- `u103` - Invalid percentage (must be ≤ 100)
- `u104` - Insufficient balance
- `u105` - No royalties available
- `u106` - Unauthorized operation
- `u107` - Invalid amount

## 🧪 Testing

Run the contract checks:

```bash
clarinet check
```

Run unit tests:

```bash
npm install
npm test
```

## 🛠️ Development

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js and npm

### Setup

1. Clone the repository
2. Install dependencies: `npm install`
3. Run checks: `clarinet check`
4. Run tests: `npm test`

## 💡 Example Workflow

1. **Alice** registers as an artist
2. **Alice** creates a track "Summer Vibes"
3. **Alice** adds **Bob** as a collaborator with 30% royalty split
4. Revenue streams in (streaming platforms, sales, etc.)
5. **Alice** calls `distribute-royalties` to allocate funds
6. Both **Alice** and **Bob** can withdraw their earnings independently

## 🔒 Security Features

- ✅ Owner-only platform fee management
- ✅ Track ownership verification for all modifications
- ✅ Artist registration required before track creation
- ✅ Collaborator must be a registered artist
- ✅ Percentage validation (cannot exceed 100%)
- ✅ Balance checks before withdrawals
- ✅ Track activation status checks

## 📝 License

MIT License

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📞 Support

For questions or issues, please open an issue on GitHub.

---

🎵 **Built with ❤️ for artists on the Stacks blockchain**

