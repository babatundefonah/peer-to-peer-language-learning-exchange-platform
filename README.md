# Peer-to-Peer Language Learning Exchange Platform

## Overview
A decentralized language learning exchange platform built on Stacks blockchain that connects language learners worldwide. Users can create profiles, offer language tutoring services, book sessions with native speakers, and earn/spend platform tokens for exchanges.

## Features
- **Language Profile Management**: Create and update language learning profiles with native and learning languages
- **Session Booking System**: Book language exchange sessions with other users  
- **Token-based Economy**: Earn tokens by teaching, spend tokens to learn from others
- **Reputation System**: Build reputation through successful completed sessions
- **Session Management**: Track active, completed, and cancelled sessions

## Smart Contracts
- `language-profiles`: Manages user profiles, language preferences, and reputation
- `session-booking`: Handles session creation, booking, cancellation, and completion

## Technology Stack
- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet (Hiro Wallet recommended)

### Installation
```bash
git clone https://github.com/babatundefonah/peer-to-peer-language-learning-exchange-platform.git
cd peer-to-peer-language-learning-exchange-platform
clarinet console
```

### Testing
```bash
clarinet test
clarinet check
```

## Contract Architecture

### Language Profiles Contract
- User profile creation and management
- Language skill level tracking
- Reputation scoring system
- Profile verification

### Session Booking Contract  
- Session creation with time slots and pricing
- Booking and payment processing
- Session completion verification
- Token distribution mechanism

## Usage
1. Create a language profile with your native and target languages
2. Browse available tutors or post your own tutoring availability
3. Book sessions using platform tokens
4. Complete sessions to earn reputation and tokens
5. Build your network of language exchange partners

## Contributing
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License
This project is licensed under the MIT License.

## Support
For support and questions, please open an issue on GitHub.
