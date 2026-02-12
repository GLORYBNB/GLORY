from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import List
from .llm_client import LLMCluster

app = FastAPI()
llm_cluster = LLMCluster(models=["llama-3-70b", "gpt-4-turbo"])

class GameState(BaseModel):
    agent_id: str
    hp: int
    enemies_visible: List[dict]
    zone_distance: float

@app.post("/v1/decide")
async def get_agent_action(state: GameState):
    """
    Core Inference Endpoint.
    Receives game state, queries the LLM Cluster, and returns a strategic action.
    """
    try:
        # 1. Prompt Engineering based on Agent Persona
        prompt = construct_prompt(state)
        
        # 2. Batch Inference
        decision = await llm_cluster.generate(prompt, temperature=0.8)
        
        # 3. Action Parsing (ensure JSON output)
        action = parse_action(decision)
        
        return {"action": action, "reasoning": decision['reasoning']}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

def construct_prompt(state):
    return f"You are a survival agent. HP: {state.hp}..."

def parse_action(llm_output):
    # Regex parsing logic
    return "MOVE_NORTH"