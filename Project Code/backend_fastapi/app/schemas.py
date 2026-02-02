from pydantic import BaseModel
from typing import List, Dict, Any # Import Dict and Any

# This class is no longer needed for the request, but can be kept for documentation
class ChatTurn(BaseModel):
    role: str
    content: str

class ChatRequest(BaseModel):
    message: str
    # --- THE FIX ---
    # Change the type hint from List[ChatTurn] to a more flexible List[Dict[str, Any]]
    # This correctly matches the raw JSON list of dictionaries sent from the Flutter app.
    history: List[Dict[str, Any]]
    # --- END FIX ---

class ChatResponse(BaseModel):
    response: str
    