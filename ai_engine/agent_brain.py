import os
import json
from langchain.llms import OpenAI
from langchain.prompts import PromptTemplate

class AgentBrain:
    def __init__(self, agent_id, traits):
        self.agent_id = agent_id
        self.traits = traits # e.g. {"aggression": 0.8, "caution": 0.2}
        self.memory = []
        self.llm = OpenAI(temperature=0.7)

    def perceive(self, game_state):
        """
        Convert raw game JSON into a natural language prompt for the LLM.
        """
        nearby_enemies = [e for e in game_state['enemies'] if e['dist'] < 50]
        prompt = f"""
        You are Agent {self.agent_id}. Your traits are {self.traits}.
        Current Status: HP {game_state['hp']}, Zone closing in {game_state['zone_timer']}s.
        Nearby Enemies: {len(nearby_enemies)}.
        
        Strategic Context:
        - If HP < 30, prioritize HEAL or FLEE.
        - If Enemy HP < 20, prioritize EXECUTE.
        - Zone damage is imminent.

        Decide your next move (ATTACK target_id | MOVE x,y | DEFEND | HEAL).
        Output ONLY the command.
        """
        return prompt

    def decide(self, game_state):
        prompt = self.perceive(game_state)
        # In production, this call is batched via vLLM for low latency
        action = self.llm(prompt).strip()
        self.memory.append({"state": game_state, "action": action})
        return action

if __name__ == "__main__":
    # Test vector for autonomous agent
    agent = AgentBrain(1, {"aggression": 0.9})
    decision = agent.decide({"hp": 80, "zone_timer": 120, "enemies": []})
    print(f"Agent Decision: {decision}")