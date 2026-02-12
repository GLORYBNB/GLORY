const WebSocket = require('ws');
const { ethers } = require("ethers");
const fs = require('fs');
const path = require('path');
require('dotenv').config();

// --- CONFIG ---
const PORT = process.env.PORT || 9527;
const PRIVATE_KEY = process.env.PRIVATE_KEY;
if (!PRIVATE_KEY) { console.error("FATAL: No PRIVATE_KEY in .env"); process.exit(1); }
const wallet = new ethers.Wallet(PRIVATE_KEY);
console.log("Server Signer Address:", wallet.address);

// --- MATCHMAKING CONFIG ---
const BOT_MATCH_TIMEOUT = 5000;        // 5s then match bot
const MATCH_TOLERANCE_INITIAL = 0.10;   // 10% power diff
const MATCH_TOLERANCE_EXPAND = 0.20;    // 20% after 3s

// --- LEADERBOARD ---
const LEADERBOARD_PATH = path.join(__dirname, 'data', 'leaderboard.json');
let leaderboard = {};

function loadLeaderboard() {
    try {
        const dir = path.dirname(LEADERBOARD_PATH);
        if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
        if (fs.existsSync(LEADERBOARD_PATH)) {
            leaderboard = JSON.parse(fs.readFileSync(LEADERBOARD_PATH, 'utf8'));
        }
    } catch(e) { console.error("Leaderboard load error:", e.message); }
}

function saveLeaderboard() {
    try { fs.writeFileSync(LEADERBOARD_PATH, JSON.stringify(leaderboard, null, 2)); }
    catch(e) { console.error("Leaderboard save error:", e.message); }
}

function updateLeaderboard(winner, loser, isBot) {
    // Winner (only real players)
    if (!winner.isBot) {
        if (!leaderboard[winner.owner]) {
            leaderboard[winner.owner] = { name: winner.name, wins: 0, losses: 0, pvpWins: 0, pvpLosses: 0, botWins: 0, botLosses: 0, streak: 0, bestStreak: 0, totalDmg: 0 };
        }
        const w = leaderboard[winner.owner];
        w.name = winner.name;
        w.wins++;
        w.streak++;
        if (w.streak > w.bestStreak) w.bestStreak = w.streak;
        if (isBot) w.botWins++; else w.pvpWins++;
    }
    
    // Loser (only real players — always record, whether vs bot or PvP)
    if (!loser.isBot) {
        if (!leaderboard[loser.owner]) {
            leaderboard[loser.owner] = { name: loser.name, wins: 0, losses: 0, pvpWins: 0, pvpLosses: 0, botWins: 0, botLosses: 0, streak: 0, bestStreak: 0, totalDmg: 0 };
        }
        const l = leaderboard[loser.owner];
        l.name = loser.name;
        l.losses++;
        if (isBot) l.botLosses++; else l.pvpLosses++;
        l.streak = 0;
    }
    
    saveLeaderboard();
}

loadLeaderboard();

// --- BOT NAMES (look like real player names) ---
const BOT_PREFIXES = ['Shadow', 'Iron', 'Storm', 'Blaze', 'Frost', 'Thunder', 'Crimson', 'Phantom', 'Void', 'Titan', 'Savage', 'Neon', 'Doom', 'Rune', 'Dread', 'Nova', 'Eclipse', 'Onyx', 'Venom', 'Apex'];
const BOT_SUFFIXES = ['Fang', 'Blade', 'Claw', 'Hammer', 'Strike', 'Wolf', 'Reaper', 'Guardian', 'Fury', 'Bane', 'Crusher', 'Slayer', 'Knight', 'Warden', 'Viper', 'Hawk', 'Dragon', 'Ghost', 'Spark', 'Edge'];
const BOT_NUMBERS = ['', '-01', '-X', '-77', '-99', '-V2', '-MK3', '', '', '']; // Some have numbers, most don't

function createBot(playerStats) {
    const variance = () => 0.85 + Math.random() * 0.30;
    const str = Math.max(5, Math.round(playerStats.str * variance()));
    const agi = Math.max(5, Math.round(playerStats.agi * variance()));
    const int = Math.max(5, Math.round(playerStats.int * variance()));
    const name = BOT_PREFIXES[Math.floor(Math.random() * BOT_PREFIXES.length)] + 
                 BOT_SUFFIXES[Math.floor(Math.random() * BOT_SUFFIXES.length)] +
                 BOT_NUMBERS[Math.floor(Math.random() * BOT_NUMBERS.length)];
    
    return {
        name: name,  // No bot indicator in name — disguised as real player
        str, agi, int,
        hp: 100 + (str * 10),
        maxHp: 100 + (str * 10),
        type: 'bot',
        id: 0,
        owner: 'BOT_' + Date.now(),
        battleId: 0,
        ws: null,
        isBot: true
    };
}

// --- GLOBAL STATE ---
let waitingQueue = [];

// --- SERVER ---
const wss = new WebSocket.Server({ port: PORT });
console.log(`Glory Arena Server (V8) running on ws://localhost:${PORT}`);
console.log(`Stake: 5,000 GLORY | Winner: 90% | Burn: 10%`);
console.log(`Matchmaking: ±10% → bot after 5s | ~50% bot win rate`);

function getPowerRating(agent) {
    return (agent.str || 0) + (agent.agi || 0) + (agent.int || 0);
}

function findMatch(player) {
    const myPower = getPowerRating(player);
    const waitTime = Date.now() - player.joinedAt;
    
    let tolerance = waitTime >= 3000 ? MATCH_TOLERANCE_EXPAND : MATCH_TOLERANCE_INITIAL;

    let bestOpponent = null;
    let minDiff = Infinity;

    for (let i = 0; i < waitingQueue.length; i++) {
        const opp = waitingQueue[i];
        if (opp.owner === player.owner) continue;
        if (opp.ws.readyState !== WebSocket.OPEN) continue;

        const oppPower = getPowerRating(opp);
        const diff = Math.abs(myPower - oppPower);
        const maxPower = Math.max(myPower, oppPower, 1);
        const diffPercent = diff / maxPower;

        if (diffPercent <= tolerance && diff < minDiff) {
            minDiff = diff;
            bestOpponent = opp;
        }
    }

    return bestOpponent;
}

wss.on('connection', (ws) => {
    ws.isAlive = true;
    ws.on('pong', () => { ws.isAlive = true; });

    ws.on('message', (message) => {
        try {
            const data = JSON.parse(message);
            
            // Mark as arena player when they join
            if (data.type === 'register_player') {
                ws.isArenaPlayer = true;
            }

            if (data.type === 'join_1v1_v7') {
                ws.isArenaPlayer = true;
                const player = {
                    ...data.agent,
                    hp: 100 + (data.agent.str * 10),
                    maxHp: 100 + (data.agent.str * 10),
                    type: 'player',
                    id: data.id,
                    owner: data.owner,
                    battleId: data.battleId,
                    ws: ws,
                    joinedAt: Date.now(),
                    mode: data.mode || 'pvp' // 'pvp' or 'practice'
                };

                // Remove existing entry for same wallet
                waitingQueue = waitingQueue.filter(p => p.owner !== player.owner);
                waitingQueue.push(player);
                
                const power = getPowerRating(player);
                console.log(`[QUEUE] ${player.name} joined (Power: ${power}, Mode: ${player.mode}). Queue: ${waitingQueue.length}`);

                // Try immediate PvP match
                const opponent = findMatch(player);
                if (opponent) {
                    startMatch(player, opponent, false);
                } else {
                    // Schedule bot match after 5s if still waiting
                    player.botTimer = setTimeout(() => {
                        if (waitingQueue.includes(player)) {
                            console.log(`[BOT] No PvP match for ${player.name} after 5s, spawning bot`);
                            waitingQueue = waitingQueue.filter(p => p !== player);
                            const bot = createBot(player);
                            
                            // Notify player
                            if (player.ws.readyState === WebSocket.OPEN) {
                                player.ws.send(JSON.stringify({ 
                                    type: 'match_found', 
                                    opponent: { name: bot.name, str: bot.str, agi: bot.agi, int: bot.int },
                                    isBot: true
                                }));
                            }
                            
                            setTimeout(() => { startBattlePvP(player, bot, true); }, 800);
                        }
                    }, BOT_MATCH_TIMEOUT);
                }
            }

            // --- Practice Mode (free, no staking) ---
            if (data.type === 'join_practice') {
                const player = {
                    ...data.agent,
                    hp: 100 + (data.agent.str * 10),
                    maxHp: 100 + (data.agent.str * 10),
                    type: 'player',
                    id: data.id || 0,
                    owner: data.owner,
                    battleId: 0,
                    ws: ws,
                    joinedAt: Date.now(),
                    mode: 'practice'
                };

                console.log(`[PRACTICE] ${player.name} starting practice match`);
                const bot = createBot(player);
                
                player.ws.send(JSON.stringify({ 
                    type: 'match_found', 
                    opponent: { name: bot.name, str: bot.str, agi: bot.agi, int: bot.int },
                    isBot: true,
                    isPractice: true
                }));
                
                setTimeout(() => { startBattlePvP(player, bot, true); }, 800);
            }

            // --- Leaderboard Request ---
            if (data.type === 'get_leaderboard') {
                const sorted = Object.entries(leaderboard)
                    .filter(([addr]) => !addr.startsWith('BOT_'))
                    .map(([addr, d]) => ({ 
                        address: addr, 
                        name: d.name, 
                        wins: d.wins, 
                        losses: d.losses,
                        pvpWins: d.pvpWins || 0,
                        pvpLosses: d.pvpLosses || 0,
                        botWins: d.botWins || 0,
                        streak: d.streak || 0,
                        bestStreak: d.bestStreak || 0,
                        winRate: d.wins + d.losses > 0 ? Math.round(d.wins / (d.wins + d.losses) * 100) : 0
                    }))
                    .sort((a, b) => b.wins - a.wins)
                    .slice(0, 100);
                
                ws.send(JSON.stringify({ type: 'leaderboard', data: sorted, total: Object.keys(leaderboard).length }));
            }

            // --- Online Count ---
            if (data.type === 'get_status') {
                ws.send(JSON.stringify({ 
                    type: 'status', 
                    online: [...wss.clients].filter(c => c.isArenaPlayer).length,
                    inQueue: waitingQueue.length,
                    totalBattles: Object.values(leaderboard).reduce((s, d) => s + d.wins, 0)
                }));
            }

        } catch (e) { console.error(e); }
    });

    ws.on('close', () => {
        // Clear bot timer if exists
        const player = waitingQueue.find(p => p.ws === ws);
        if (player && player.botTimer) clearTimeout(player.botTimer);
        waitingQueue = waitingQueue.filter(p => p.ws !== ws);
    });
});

function startMatch(player, opponent, isBot) {
    // Clear bot timers
    if (player.botTimer) clearTimeout(player.botTimer);
    if (opponent.botTimer) clearTimeout(opponent.botTimer);
    
    // Remove from queue
    waitingQueue = waitingQueue.filter(p => p !== player && p !== opponent);
    
    const p1Power = getPowerRating(player);
    const p2Power = getPowerRating(opponent);
    console.log(`[MATCH] ${player.name} (${p1Power}) VS ${opponent.name} (${p2Power})`);
    
    // Notify both
    if (player.ws.readyState === WebSocket.OPEN) {
        player.ws.send(JSON.stringify({ type: 'match_found', opponent: { name: opponent.name, str: opponent.str, agi: opponent.agi, int: opponent.int }, isBot: false }));
    }
    if (opponent.ws.readyState === WebSocket.OPEN) {
        opponent.ws.send(JSON.stringify({ type: 'match_found', opponent: { name: player.name, str: player.str, agi: player.agi, int: player.int }, isBot: false }));
    }
    
    setTimeout(() => { startBattlePvP(player, opponent, false); }, 800);
}

// Periodic PvP matching
setInterval(() => {
    waitingQueue = waitingQueue.filter(p => p.ws && p.ws.readyState === WebSocket.OPEN);
    if (waitingQueue.length >= 2) {
        for (const player of [...waitingQueue]) {
            if (!waitingQueue.includes(player)) continue;
            const opp = findMatch(player);
            if (opp) startMatch(player, opp, false);
        }
    }
}, 3000);

// --- BATTLE LOGIC ---
function startBattlePvP(p1, p2, isBot) {
    let turn = 0;
    const totalTurns = [];
    console.log(`[BATTLE] ${p1.name} vs ${p2.name} ${isBot ? '(BOT)' : '(PVP)'}`);
    
    const battleInterval = setInterval(async () => {
        // Check disconnect (only for real players)
        if (p1.ws && p1.ws.readyState !== WebSocket.OPEN) {
            clearInterval(battleInterval);
            console.log("[BATTLE] Aborted: P1 disconnected");
            return;
        }
        if (!isBot && p2.ws && p2.ws.readyState !== WebSocket.OPEN) {
            clearInterval(battleInterval);
            console.log("[BATTLE] Aborted: P2 disconnected");
            return;
        }

        turn++;
        const attacker = turn % 2 !== 0 ? p1 : p2;
        const defender = turn % 2 !== 0 ? p2 : p1;
        
        let logMsg = "";
        let damage = 0;
        let actionType = "attack"; // attack, dodge, crit
        
        // Dodge (AGI based, capped at 40%)
        const dodgeChance = Math.min(40, defender.agi * 0.5); 
        if (Math.random() * 100 < dodgeChance) {
            logMsg = `${attacker.name} attacks but ${defender.name} dodges!`;
            actionType = "dodge";
        } else {
            const baseDmg = Math.max(1, attacker.str + Math.floor(Math.random() * 3) - 1);
            const defense = defender.int * 0.15;
            const rawDmg = Math.max(1, baseDmg - defense);
            
            const critChance = Math.min(30, attacker.int * 0.5);
            const isCrit = Math.random() * 100 < critChance;
            damage = isCrit ? Math.floor(rawDmg * 1.8) : Math.floor(rawDmg);
            
            defender.hp -= damage;
            if (isCrit) {
                logMsg = `${attacker.name} CRITICAL HIT! ${damage} DMG to ${defender.name}!`;
                actionType = "crit";
            } else {
                logMsg = `${attacker.name} attacks ${defender.name} for ${damage} DMG.`;
                actionType = "attack";
            }
        }

        totalTurns.push({ attacker: attacker.name, damage, actionType });

        // Send round
        const roundData = (perspective) => ({
            type: 'round',
            turn: turn,
            log: logMsg,
            actionType: actionType,
            attacker: attacker === perspective ? 'player' : 'enemy',
            target: defender === perspective ? 'player' : 'enemy',
            playerHp: perspective === p1 ? p1.hp : p2.hp,
            playerMaxHp: perspective === p1 ? p1.maxHp : p2.maxHp,
            enemyHp: perspective === p1 ? p2.hp : p1.hp,
            enemyMaxHp: perspective === p1 ? p2.maxHp : p1.maxHp,
            damage: damage,
            isBot: isBot
        });

        if (p1.ws && p1.ws.readyState === WebSocket.OPEN) {
            p1.ws.send(JSON.stringify(roundData(p1)));
        }
        if (!isBot && p2.ws && p2.ws.readyState === WebSocket.OPEN) {
            p2.ws.send(JSON.stringify(roundData(p2)));
        }

        // End check
        if (defender.hp <= 0) {
            clearInterval(battleInterval);
            
            const winner = attacker;
            const loser = defender;
            
            // Update leaderboard
            updateLeaderboard(winner, loser, isBot);
            
            // Sign for winner (always sign — bot matches also pay out from contract)
            let signature = "0x";
            let nonce = Date.now();
            
            if (winner.battleId) {
                try {
                    const hash = ethers.solidityPackedKeccak256(
                        ["uint256", "bool", "uint256", "address"],
                        [winner.battleId, true, nonce, winner.owner]
                    );
                    signature = await wallet.signMessage(ethers.getBytes(hash));
                } catch(e) { console.error("Sign Error", e); }
            }

            // Loser signature (only for real players)
            let loserSignature = "0x";
            let loserNonce = Date.now() + 1;
            if (!isBot && loser.battleId) {
                try {
                    const hash = ethers.solidityPackedKeccak256(
                        ["uint256", "bool", "uint256", "address"],
                        [loser.battleId, false, loserNonce, loser.owner]
                    );
                    loserSignature = await wallet.signMessage(ethers.getBytes(hash));
                } catch(e) { console.error("Loser Sign Error", e); }
            }
            
            // Winner message (real player)
            if (winner.ws && winner.ws.readyState === WebSocket.OPEN) {
                winner.ws.send(JSON.stringify({
                    type: 'end',
                    winner: winner.name,
                    isWin: true,
                    isBot: isBot,
                    turns: turn,
                    reward: winner.battleId ? { battleId: winner.battleId, nonce, signature } : null
                }));
            }
            
            // Loser message (real player only)
            if (!isBot && loser.ws && loser.ws.readyState === WebSocket.OPEN) {
                loser.ws.send(JSON.stringify({
                    type: 'end',
                    winner: winner.name,
                    isWin: false,
                    isBot: false,
                    turns: turn,
                    reward: loser.battleId ? { battleId: loser.battleId, nonce: loserNonce, signature: loserSignature } : null
                }));
            }

            // Player lost to bot — send defeat to p1
            if (isBot && winner.isBot && p1.ws && p1.ws.readyState === WebSocket.OPEN) {
                // Sign for player's loss settlement
                let playerLossSig = "0x";
                let playerLossNonce = Date.now() + 2;
                if (p1.battleId) {
                    try {
                        const hash = ethers.solidityPackedKeccak256(
                            ["uint256", "bool", "uint256", "address"],
                            [p1.battleId, false, playerLossNonce, p1.owner]
                        );
                        playerLossSig = await wallet.signMessage(ethers.getBytes(hash));
                    } catch(e) { console.error("Player loss sign error", e); }
                }
                p1.ws.send(JSON.stringify({
                    type: 'end',
                    winner: winner.name,
                    isWin: false,
                    isBot: true,
                    turns: turn,
                    reward: p1.battleId ? { battleId: p1.battleId, nonce: playerLossNonce, signature: playerLossSig } : null
                }));
            }

            console.log(`[BATTLE] ${winner.name} wins in ${turn} turns! ${isBot ? '(vs BOT)' : '(PVP)'}`);
        }
    }, 800);
}

// Heartbeat
setInterval(() => {
    wss.clients.forEach(ws => {
        if (!ws.isAlive) return ws.terminate();
        ws.isAlive = false;
        ws.ping();
    });
}, 30000);

// --- REST API for Leaderboard (HTTP fallback) ---
const http = require('http');
const httpServer = http.createServer((req, res) => {
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Content-Type', 'application/json');
    
    if (req.url === '/api/leaderboard') {
        const sorted = Object.entries(leaderboard)
            .filter(([addr]) => !addr.startsWith('BOT_'))
            .map(([addr, d]) => ({ 
                address: addr, name: d.name, wins: d.wins, losses: d.losses,
                pvpWins: d.pvpWins || 0, botWins: d.botWins || 0,
                streak: d.streak || 0, bestStreak: d.bestStreak || 0,
                winRate: d.wins + d.losses > 0 ? Math.round(d.wins / (d.wins + d.losses) * 100) : 0
            }))
            .sort((a, b) => b.wins - a.wins)
            .slice(0, 100);
        res.end(JSON.stringify({ data: sorted, total: Object.keys(leaderboard).length }));
    } else if (req.url === '/api/status') {
        res.end(JSON.stringify({ 
            online: [...wss.clients].filter(c => c.isArenaPlayer).length, inQueue: waitingQueue.length,
            totalBattles: Object.values(leaderboard).reduce((s, d) => s + d.wins, 0)
        }));
    } else {
        res.statusCode = 404;
        res.end('{"error":"not found"}');
    }
});
httpServer.listen(9528, () => console.log('API server on http://localhost:9528'));
