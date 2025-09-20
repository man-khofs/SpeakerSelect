# SpeakerSelect

SpeakerSelect is a decentralized community voting platform for event programming and presentation topic selection built on the Stacks blockchain. This smart contract enables communities to democratically select speakers and presentation topics for events through a transparent voting mechanism.

## Overview

The SpeakerSelect contract allows community members to submit presentation proposals, vote on them, and manage voting periods for event programming decisions. All interactions are recorded on-chain, ensuring transparency and immutability of the voting process.

## Features

- **Proposal Submission**: Community members can submit presentation proposals with title, description, and speaker information
- **Decentralized Voting**: Registered voters can vote on proposals they find interesting
- **Automatic Voter Registration**: Users are automatically registered when submitting proposals or voting
- **Vote Tracking**: Prevents double voting and tracks all votes transparently
- **Voting Period Management**: Contract owner can set and manage voting deadlines
- **Real-time Results**: Live vote counts and proposal rankings
- **Owner Controls**: Administrative functions for managing voting periods

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Contract Details

- **Contract Name**: SpeakerSelect
- **File**: `contracts/SpeakerSelect.clar`
- **Test Suite**: TypeScript with Vitest framework

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- Node.js (v18 or later)
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SpeakerSelect
```

2. Navigate to the contract directory:
```bash
cd SpeakerSelect_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Running Tests

Execute the test suite to verify contract functionality:

```bash
npm test
```

For test coverage and cost analysis:
```bash
npm run test:report
```

For continuous testing during development:
```bash
npm run test:watch
```

### Contract Interaction Examples

#### Submit a Proposal
```clarity
(contract-call? .SpeakerSelect submit-proposal
  "Building DeFi on Stacks"
  "An in-depth look at decentralized finance applications on the Stacks blockchain"
  "John Doe")
```

#### Vote for a Proposal
```clarity
(contract-call? .SpeakerSelect vote-for-proposal u1)
```

#### Check Proposal Details
```clarity
(contract-call? .SpeakerSelect get-proposal u1)
```

#### Register as Voter
```clarity
(contract-call? .SpeakerSelect register-voter)
```

## Contract Functions Documentation

### Public Functions

#### `register-voter()`
- **Purpose**: Register the caller as a voter
- **Access**: Public
- **Returns**: `(response bool uint)`
- **Description**: Allows any user to register as a voter in the system

#### `submit-proposal(title, description, speaker)`
- **Purpose**: Submit a new presentation proposal
- **Parameters**:
  - `title`: string-ascii 100 - Proposal title
  - `description`: string-ascii 500 - Detailed description
  - `speaker`: string-ascii 50 - Speaker name
- **Access**: Public
- **Returns**: `(response uint uint)` - Returns proposal ID on success
- **Description**: Creates a new proposal and automatically registers the submitter as a voter

#### `vote-for-proposal(proposal-id)`
- **Purpose**: Vote for a specific proposal
- **Parameters**:
  - `proposal-id`: uint - ID of the proposal to vote for
- **Access**: Public
- **Returns**: `(response bool uint)`
- **Description**: Casts a vote for the specified proposal, preventing double voting

#### `set-voting-period-end(end-block)`
- **Purpose**: Set the ending block for voting period
- **Parameters**:
  - `end-block`: uint - Block height when voting ends
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`
- **Description**: Administrative function to set voting deadline

#### `end-voting-period()`
- **Purpose**: End voting period immediately
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`
- **Description**: Administrative function to close voting early

### Read-Only Functions

#### `get-proposal(proposal-id)`
- **Purpose**: Retrieve proposal details
- **Parameters**: `proposal-id`: uint
- **Returns**: Proposal object with all details

#### `get-proposal-count()`
- **Purpose**: Get total number of proposals
- **Returns**: uint - Total proposal count

#### `has-voted(proposal-id, voter)`
- **Purpose**: Check if a user has voted for a specific proposal
- **Parameters**:
  - `proposal-id`: uint
  - `voter`: principal
- **Returns**: bool

#### `is-registered-voter(voter)`
- **Purpose**: Check if a user is registered to vote
- **Parameters**: `voter`: principal
- **Returns**: bool

#### `get-voting-period-end()`
- **Purpose**: Get the voting period end block
- **Returns**: uint

#### `is-voting-active()`
- **Purpose**: Check if voting is currently active
- **Returns**: bool

#### `get-contract-owner()`
- **Purpose**: Get the contract owner address
- **Returns**: principal

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract in the REPL:
```clarity
::deploy .SpeakerSelect
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Error Codes

The contract defines the following error codes:

- `u100`: ERR_UNAUTHORIZED - Caller not authorized for this action
- `u101`: ERR_PROPOSAL_NOT_FOUND - Proposal ID does not exist
- `u102`: ERR_VOTING_CLOSED - Voting period has ended
- `u103`: ERR_ALREADY_VOTED - User has already voted for this proposal
- `u104`: ERR_INVALID_PROPOSAL - Invalid proposal data
- `u105`: ERR_VOTING_PERIOD_ENDED - Voting period has ended

## Security Notes

### Access Controls

- **Proposal Submission**: Open to all users
- **Voting**: Open to all users (automatic registration)
- **Voting Period Management**: Restricted to contract owner only

### Security Features

- **Double Voting Prevention**: Each user can only vote once per proposal
- **Immutable Records**: All votes and proposals are stored immutably on-chain
- **Transparent Process**: All contract interactions are publicly verifiable
- **Owner Verification**: Administrative functions require contract owner authorization

### Best Practices

1. **Voting Period Management**: Set appropriate voting periods to allow sufficient participation
2. **Proposal Quality**: Encourage detailed, well-structured proposals
3. **Community Guidelines**: Establish clear guidelines for proposal submissions
4. **Regular Monitoring**: Monitor voting activity and proposal quality

### Known Limitations

- **Scalability**: Large numbers of proposals may require pagination in frontend applications
- **Gas Costs**: Each vote incurs transaction fees on the Stacks blockchain
- **Proposal Editing**: Submitted proposals cannot be modified after submission

## Data Structures

### Proposals Map
```clarity
{
  title: (string-ascii 100),
  description: (string-ascii 500),
  speaker: (string-ascii 50),
  votes: uint,
  submitted-at: uint,
  submitted-by: principal
}
```

### Votes Map
```clarity
{
  proposal-id: uint,
  voter: principal
} -> {
  voted: bool
}
```

### Registered Voters Map
```clarity
{
  voter: principal
} -> {
  registered: bool
}
```

## Development

### Project Structure

```
SpeakerSelect_contract/
├── contracts/
│   └── SpeakerSelect.clar     # Main contract
├── tests/
│   └── SpeakerSelect.test.ts  # Test suite
├── settings/
│   ├── Devnet.toml           # Development settings
│   ├── Testnet.toml          # Testnet settings
│   └── Mainnet.toml          # Mainnet settings
├── Clarinet.toml             # Project configuration
├── package.json              # Dependencies
└── vitest.config.js          # Test configuration
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please open an issue in the project repository.