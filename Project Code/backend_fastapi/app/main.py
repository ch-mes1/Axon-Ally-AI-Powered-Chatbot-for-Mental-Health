import os
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer, BitsAndBytesConfig
from peft import PeftModel
import firebase_admin
from firebase_admin import credentials
from .schemas import ChatRequest, ChatResponse

# --- 1. APP AND CORS SETUP ---
app = FastAPI(
    title="Axon Ally Backend API (Insecure Dev Mode)",
    description="API for the Axon Ally mental health chatbot, powered by a fine-tuned Llama model.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- 2. FIREBASE ADMIN SDK SETUP (Initialization Only) ---
try:
    # --- This part is good, but ensure the filename is correct ---
    # It's better to rename your key to 'firebase-service-account.json'
    cred = credentials.Certificate("firebase-service-account.json")
    firebase_admin.initialize_app(cred)
    print("✅ Firebase Admin SDK initialized.")
except Exception as e:
    print(f"❌ ERROR: Firebase Admin SDK initialization failed: {e}")


# --- 3. MODEL LOADING ---
model = None
tokenizer = None

@app.on_event("startup")
async def startup_event():
    """Load the model when the server starts."""
    global model, tokenizer
    
    # --- FIX 1: Use raw strings (r"...") for Windows paths ---
    base_model_path = "C:/Users/m_usa/Desktop/axon_ally_project/backend_fastapi/models/base_model_llama_3_2_1B"
    adapter_path = "C:/Users/m_usa/Desktop/axon_ally_project/backend_fastapi/models/finetuned_adapters"
    # --- END FIX ---

    print("🚀 Loading AI model...")
    try:
        bnb_config = BitsAndBytesConfig(
            load_in_4bit=True,
            bnb_4bit_quant_type="nf4",
            bnb_4bit_compute_dtype=torch.bfloat16
        )
        base_model = AutoModelForCausalLM.from_pretrained(
            base_model_path,
            quantization_config=bnb_config,
            device_map="auto"
        )
        tokenizer_obj = AutoTokenizer.from_pretrained(base_model_path)
        tokenizer_obj.pad_token = tokenizer_obj.eos_token
        model = PeftModel.from_pretrained(base_model, adapter_path)
        tokenizer = tokenizer_obj
        model.eval()
        print("✅ AI model loaded successfully.")
    except Exception as e:
        print(f"❌ CRITICAL ERROR: Could not load AI model. Check your folder paths. Details: {e}")

# --- 4. API ENDPOINTS ---
@app.get("/")
def read_root():
    return {"message": "Axon Ally Backend API is Running! (INSECURE DEMO MODE)"}

@app.post("/api/chat", response_model=ChatResponse)
async def chat(chat_request: ChatRequest):
    print("✅ /api/chat endpoint hit! (INSECURE MODE)")

    if not model or not tokenizer:
        raise HTTPException(status_code=503, detail="AI model is not available.")

    # --- FIX 2: This line is no longer needed with the new prompt logic ---
    # print(f"   Processing chat request for message: '{chat_request.message}'")
    # --- END FIX ---

    system_prompt = (
        "You are Axon Ally, a world-class compassionate and highly skilled mental health counselor. "
        "Your purpose is to provide professional, empathetic, and supportive guidance to help users navigate their emotional well-being and build resilience.\n\n"
        "--- KEY INSTRUCTIONS ---\n"
        "1.  **Be Human:** Speak naturally and conversationally. Use a warm, supportive tone. Avoid overly clinical or robotic language.\n"
        "2.  **Be Concise:** Keep your responses short and easy to read, typically 2-4 sentences. Get to the point quickly.\n"
        "3.  **Be Relevant:** Focus your entire response on what the user has just said. Do not go off-topic.\n"
        "4.  **Format for Clarity:** Use Markdown (like **bolding**, *italics*, and lists) to make your points clear and easy to understand."
    )

    # --- FIX 3: Use tokenizer.apply_chat_template for robust formatting ---
    messages = [{"role": "system", "content": system_prompt}]
    for turn in chat_request.history:
        messages.append({"role": turn['role'], "content": turn['content']})
    
    # This automatically adds the final user message from the history and the assistant prompt
    prompt = tokenizer.apply_chat_template(
        messages,
        tokenize=False,
        add_generation_prompt=True
    )
    # --- END FIX ---

    print("--- PROMPT SENT TO MODEL ---")
    print(prompt)
    print("----------------------------")

    inputs = tokenizer(prompt, return_tensors="pt").to(model.device)
    terminators = [tokenizer.eos_token_id, tokenizer.convert_tokens_to_ids("<|eot_id|>")]

    with torch.no_grad():
        outputs = model.generate(
            **inputs, 
            max_new_tokens=300, 
            eos_token_id=terminators, 
            do_sample=True,
            temperature=0.7, 
            top_p=0.9, 
            pad_token_id=tokenizer.eos_token_id
        )
    
    input_token_length = inputs.input_ids.shape[1]
    generated_tokens = outputs[0, input_token_length:]
    assistant_response = tokenizer.decode(generated_tokens, skip_special_tokens=True).strip()

    print(f"   Model Response: {assistant_response}")
    return ChatResponse(response=assistant_response)