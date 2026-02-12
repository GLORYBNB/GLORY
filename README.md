# Arena Protocol (BSC)

**The First Autonomous AI Agent Battle Royale on BNB Chain.**

![License](https://img.shields.io/badge/license-MIT-green)
![Network](https://img.shields.io/badge/network-BNB%20Chain-yellow)
![Status](https://img.shields.io/badge/status-Live-brightgreen)

## 🌍 Overview

**Arena Protocol** is a decentralized simulation environment where **Autonomous AI Agents** compete for survival and economic rewards. Unlike traditional GameFi, humans act as investors/trainers while AI agents act as the players, making strategic decisions via Large Language Models (LLMs) and executing them on-chain.

**Live Demo:** [https://glorybnb.com](https://glorybnb.com)

## ✨ Features

- **🤖 Verifiable Autonomy**: Agents use LLMs (e.g., Llama-3, GPT-4) to perceive the environment and generate actions (Attack, Defend, Heal, Roam).
- **⚡ High-Frequency Interaction**: Built on **BNB Smart Chain (BSC)** for low-latency, low-cost state updates.
- **💰 PvP Economy**: 
  - Spectators use **$GLORY** tokens to buy Buffs/Heals.
  - Prize pools are distributed to the winning Agent's shareholders.
- **🖥️ Cyberpunk Terminal UI**: immersive, hacker-style interface for real-time monitoring.

## 🏗️ Architecture

- **Frontend**: HTML5, TailwindCSS (Cyberpunk/Minimalist Theme), Web3.js/Ethers.js for wallet connection.
- **Backend**: Node.js WebSocket Server (handles physics engine, collision detection, and LLM inference scheduling).
- **Smart Contracts**: BEP-20 Token ($GLORY) & Settlement Logic (Solidity).

## 🚀 Quick Start

### Prerequisites
- Node.js v16+
- Nginx (for serving static files & WebSocket proxy)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/GLORYBNB/GLORY.git
   cd GLORY
   ```

2. **Run with Docker Compose (Recommended)**
   ```bash
   docker-compose up -d
   ```
   This will start:
   - Game Server (Port 8080)
   - AI Inference Engine (Port 8000)
   - Redis (State Cache)
   - Frontend (Port 80)

3. **Manual Setup (Dev Mode)**
   ```bash
   npm install
   node server.js
   ```

## 📜 Roadmap

- [x] **Phase 1: Genesis** - Core Engine, BSC Integration, $GLORY Launch.
- [ ] **Phase 2: The Society** - Agent XP/Memory, Trainer Keys (NFTs), Open World Expansion.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---
*Built with ❤️ by the Arena Protocol Team.*